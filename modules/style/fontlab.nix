{ inputs, lib, ... }:
let
  curves = {
    freetype     = "500,400,1000,275,1667,275,2333,0";
    lucidglyph   = "500,400,1000,400,2500,400,4000,0";
    strong_small = "500,500,1000,500,2500,400,4000,0";
  };

  curve    = curves.lucidglyph;
  uiWeight = 500;

  mkShim = pkgs: pkgs.stdenv.mkDerivation {
    pname   = "fontlab-text-shim";
    version = "unstable";
    src     = inputs.fontlab;

    # Fix BridgeNormalizedCoords SmallVec detection on LTO builds (Helium)
    # and non-LTO Chromium 159 builds where the load sits past byte 220.
    patches = [
      (pkgs.writeText "fontlab-detect-smallvec.patch" ''
        diff --git a/chromium/text-shim.c b/chromium/text-shim.c
        --- a/chromium/text-shim.c
        +++ b/chromium/text-shim.c
        @@ -1268,63 +1268,95 @@ static int looks_like_fontations_gen_image(const uint8_t *fn);
         // fBridgeFontRef, fBridgeNormalizedCoords offsets on `ctx`, and BridgeNormalizedCoords
         // internal layout (handles Skia/skrifa shifts across Chromium/Electron versions).
         // Returns 1 if fBridgeFontRef was positively identified, 0 otherwise (fail closed).
        +static int scan_smallvec_access(const uint8_t *code, size_t len, int nc_reg) {
        +  int rex_b = (nc_reg >= 8) ? 1 : 0;
        +  uint8_t rm = (uint8_t)(nc_reg & 7);
        +  for (size_t j = 0; j + 8 <= len; j++) {
        +    // mov disp8(%nc_reg), %r64  ->  48/4c (+rex_b) 8b <mod=01, rm=nc_reg&7> <disp8>
        +    uint8_t rex = code[j];
        +    if ((rex & 0xfb) == (uint8_t)(0x48 | rex_b) && code[j + 1] == 0x8b &&
        +        (code[j + 2] & 0xc7) == (uint8_t)(0x40 | rm)) {
        +      uint8_t off = code[j + 3];
        +      if (off >= 0x10 && off <= 0x60 && (off & 7) == 0) {
        +        for (size_t k = j + 4; k + 4 <= j + 20 && k + 4 <= len; k++) {
        +          if ((code[k] == 0x48 || code[k] == 0x49) && code[k + 1] == 0x83 &&
        +              (code[k + 2] & 0xf8) == 0xf8 && code[k + 3] == 0x09) {
        +            ctx_nc_layout = NC_LAYOUT_SMALLVEC;
        +            ctx_nc_base = (size_t)(off - 0x10);
        +            return 1;
        +          }
        +        }
        +      }
        +    }
        +  }
        +  return 0;
        +}
        +
         static int detect_ctx_offsets(const uint8_t *gm, uintptr_t exec_s, uintptr_t exec_e) {
        -  size_t found_bref = 0, found_nc = 0, nc_pos = 0;
        -  for (size_t i = 0; i + 7 <= 220; i++) {
        +  size_t found_bref = 0, found_nc = 0;
        +  size_t gm_len = (exec_e > (uintptr_t)gm) ? (exec_e - (uintptr_t)gm) : 0;
        +  if (gm_len > 900) gm_len = 900;
        +  size_t bref_lim = gm_len < 220 ? gm_len : 220;
        +  for (size_t i = 0; i + 7 <= bref_lim; i++) {
             // mov disp32(%rsi/%r14), %rdi  ->  48/49 8b be <disp32>
        -    if (!found_bref && (gm[i] == 0x48 || gm[i] == 0x49) && gm[i + 1] == 0x8b && gm[i + 2] == 0xbe) {
        +    if ((gm[i] == 0x48 || gm[i] == 0x49) && gm[i + 1] == 0x8b && gm[i + 2] == 0xbe) {
               int32_t d;
               memcpy(&d, gm + i + 3, 4);
        -      if (d >= 0x70 && d <= 0x180 && (d & 7) == 0) found_bref = (size_t)d;
        -    }
        -    // mov disp32(%rsi/%r14), %rsi  ->  48/49 8b b6 <disp32>
        -    if (found_bref && !found_nc && (gm[i] == 0x48 || gm[i] == 0x49) && gm[i + 1] == 0x8b && gm[i + 2] == 0xb6) {
        -      int32_t d;
        -      memcpy(&d, gm + i + 3, 4);
        -      if ((size_t)d > found_bref && (size_t)d <= found_bref + 32 && (d & 7) == 0) {
        -        found_nc = (size_t)d;
        -        nc_pos = i + 7;
        +      if (d >= 0x70 && d <= 0x180 && (d & 7) == 0) {
        +        found_bref = (size_t)d;
                 break;
               }
             }
           }
           if (!found_bref) return 0;
           ctx_bref_off = found_bref;
        -  ctx_ncoords_off = found_nc ? found_nc : (found_bref + 8);
        +  ctx_ncoords_off = found_bref + 8;
           ctx_nc_layout = NC_LAYOUT_ENUM_V1;
           ctx_nc_base = 0;
        -  // Inspect the first Rust FFI callee taking nc in %rsi (unhinted_advance_width_or_zero)
        -  // to detect whether BridgeNormalizedCoords uses the newer SmallVec Location layout
        -  // (`mov disp8(%rsi), %reg; ...; cmp $9, %reg`).
        -  if (nc_pos > 0 && exec_s < exec_e) {
        -    for (size_t i = nc_pos; i + 5 <= 220; i++) {
        -      if (gm[i] != 0xe8) continue;
        -      int32_t disp;
        -      memcpy(&disp, gm + i + 1, 4);
        -      uintptr_t target = (uintptr_t)(gm + i + 5) + (intptr_t)disp;
        -      if (target < exec_s || target + 96 > exec_e || (target & 15) != 0) continue;
        -      const uint8_t *fn = (const uint8_t *)target;
        -      int is_pro = (fn[0] == 0x55 && fn[1] == 0x48 && fn[2] == 0x89 && fn[3] == 0xe5) ||
        -                   (fn[0] == 0xf3 && fn[1] == 0x0f && fn[2] == 0x1e && fn[3] == 0xfa);
        -      if (!is_pro) continue;
        -      for (size_t j = 0; j + 8 <= 96; j++) {
        -        // mov disp8(%rsi), %r64  ->  48/4c 8b <mod=01, rm=110 (6)> <disp8>
        -        if ((fn[j] == 0x48 || fn[j] == 0x4c) && fn[j + 1] == 0x8b &&
        -            (fn[j + 2] & 0xc7) == 0x46) {
        -          uint8_t off = fn[j + 3];
        -          if (off >= 0x10 && off <= 0x60 && (off & 7) == 0) {
        -            for (size_t k = j + 4; k + 4 <= j + 20 && k + 4 <= 96; k++) {
        -              if ((fn[k] == 0x48 || fn[k] == 0x49) && fn[k + 1] == 0x83 &&
        -                  (fn[k + 2] & 0xf8) == 0xf8 && fn[k + 3] == 0x09) {
        -                ctx_nc_layout = NC_LAYOUT_SMALLVEC;
        -                ctx_nc_base = (size_t)(off - 0x10);
        -                return 1;
        -              }
        -            }
        -          }
        +
        +  // Scan generateMetrics for loads of fBridgeNormalizedCoords (disp32 in (bref, bref+32]),
        +  // supporting both inlined LTO access (e.g. Helium) and non-inlined calls past byte 220
        +  // (e.g. nixpkgs Chromium).
        +  for (size_t i = 0; i + 7 <= gm_len; i++) {
        +    uint8_t rex = gm[i];
        +    if ((rex & 0xf8) != 0x48 || gm[i + 1] != 0x8b) continue;
        +    uint8_t modrm = gm[i + 2];
        +    if ((modrm & 0xc0) != 0x80) continue;
        +    uint8_t base_rm = modrm & 7;
        +    if (base_rm == 4 || base_rm == 5) continue;   // skip SIB / %rbp
        +    int32_t d;
        +    memcpy(&d, gm + i + 3, 4);
        +    if ((size_t)d <= found_bref || (size_t)d > found_bref + 32 || (d & 7) != 0) continue;
        +    int dst_reg = ((rex & 4) ? 8 : 0) | ((modrm >> 3) & 7);
        +    if (!found_nc || (size_t)d < found_nc) {
        +      found_nc = (size_t)d;
        +      ctx_ncoords_off = found_nc;
        +    }
        +    size_t after = i + 7;
        +    size_t rem = gm_len > after ? gm_len - after : 0;
        +    if (rem >= 8 && scan_smallvec_access(gm + after, rem < 128 ? rem : 128, dst_reg)) {
        +      ctx_ncoords_off = (size_t)d;
        +      return 1;
        +    }
        +    if (dst_reg == 6 && exec_s < exec_e) {   // passed in %rsi to Rust FFI callee
        +      size_t call_lim = after + 128;
        +      if (call_lim > gm_len) call_lim = gm_len;
        +      for (size_t c = after; c + 5 <= call_lim; c++) {
        +        if (gm[c] != 0xe8) continue;
        +        int32_t disp;
        +        memcpy(&disp, gm + c + 1, 4);
        +        uintptr_t target = (uintptr_t)(gm + c + 5) + (intptr_t)disp;
        +        if (target < exec_s || target + 96 > exec_e || (target & 15) != 0) continue;
        +        const uint8_t *fn = (const uint8_t *)target;
        +        int is_pro = (fn[0] == 0x55 && fn[1] == 0x48 && fn[2] == 0x89 && fn[3] == 0xe5) ||
        +                     (fn[0] == 0xf3 && fn[1] == 0x0f && fn[2] == 0x1e && fn[3] == 0xfa);
        +        if (!is_pro) continue;
        +        if (scan_smallvec_access(fn, 96, 6)) {
        +          ctx_ncoords_off = (size_t)d;
        +          return 1;
                 }
        +        break;
               }
        -      break;
             }
           }
           return 1;
         }
      '')
    ];

    buildPhase = ''
      runHook preBuild
      $CC -O2 -Wall -Wextra -shared -fPIC -o fontlab-text-shim.so chromium/text-shim.c -ldl
      runHook postBuild
    '';

    installPhase = ''
      runHook preInstall
      install -Dm755 fontlab-text-shim.so $out/lib/fontlab-text-shim.so
      runHook postInstall
    '';
  };

  mkStatusCli = pkgs: pkgs.writers.writePython3Bin "fontlab-status" { } ''
    import os
    import struct
    from pathlib import Path

    STRUCT = struct.Struct("<4sIiBBBBHHHH32s16sQQQQ")
    sdir = Path(os.environ.get("XDG_RUNTIME_DIR", "/run/user/1000")) / "fontlab"
    if not sdir.is_dir():
        print("No live fontlab status files found in", sdir)
        raise SystemExit(0)

    by_exe = {}
    for p in sorted(sdir.glob("status-*.bin")):
        try:
            raw = p.read_bytes()
        except OSError:
            continue
        if len(raw) < STRUCT.size:
            continue
        vals = STRUCT.unpack_from(raw)
        if vals[0] != b"FLST" or vals[1] != 1:
            continue
        pid = vals[2]
        if pid != 1 and not Path(f"/proc/{pid}").is_dir():
            continue
        exe = vals[11].split(b"\0", 1)[0].decode("utf-8", "replace")
        if exe.endswith("_crashpad_handler"):
            continue
        by_exe.setdefault(exe, []).append(vals)

    if not by_exe:
        print("No running Chromium/Electron/CEF apps reporting fontlab telemetry.")
        raise SystemExit(0)

    for exe, rows in sorted(by_exe.items()):
        hooked = any(r[3] for r in rows)
        ft = sum(r[13] for r in rows)
        fb = sum(r[14] for r in rows)
        ui = sum(r[15] for r in rows)
        ps = sum(r[16] for r in rows)
        layout = "smallvec" if any(r[6] == 1 for r in rows) else "enum"
        if not hooked:
            state = "Skia"
        elif fb >= 10 and fb * 20 > max(ft, 1):
            state = "Fallback!"
        elif ft > 0:
            state = "FreeType"
        else:
            state = "Hooked (idle)"
        print(
            f"{exe:16s} {state:14s} ft={ft:<6d} ui_var={ui:<5d} "
            f"fallback={fb:<4d} pass={ps:<4d} [{layout}]"
        )
  '';

  iconFamilies = [
    "Font Awesome"
    "codicon"
    "Symbols Nerd Font"
    "Material Symbols"
    "Material Icons"
    "Google Symbols"
  ];

  iconRulesXml = lib.concatMapStringsSep "\n" (family: ''
    <match target="font">
      <test name="family" qual="any" compare="contains"><string>${family}</string></test>
      <edit name="hinting" mode="assign"><bool>false</bool></edit>
      <edit name="embolden" mode="assign"><bool>false</bool></edit>
    </match>
  '') iconFamilies;
in
{
  flake.modules.nixos.desktop = { pkgs, ... }:
  let
    shim = mkShim pkgs;
  in
  {
    fonts.fontconfig = {
      useEmbeddedBitmaps = false;

      hinting.style = lib.mkForce "slight";
      subpixel.rgba = lib.mkForce "none";

      localConf = ''
        <?xml version="1.0"?>
        <!DOCTYPE fontconfig SYSTEM "urn:fontconfig:fonts.dtd">
        <fontconfig>
          <!-- Keep icon fonts unhinted/undarkened and hide Droid Sans Fallback so CJK uses Noto. -->
          ${iconRulesXml}
          <selectfont><rejectfont>
            <pattern><patelt name="family"><string>Droid Sans Fallback</string></patelt></pattern>
            <pattern><patelt name="family"><string>Droid Sans Japanese</string></patelt></pattern>
          </rejectfont></selectfont>
        </fontconfig>
      '';
    };

    environment.sessionVariables = {
      FREETYPE_PROPERTIES = lib.concatStringsSep " " [
        "autofitter:no-stem-darkening=0"
        "autofitter:darkening-parameters=${curve}"
        "cff:no-stem-darkening=0"
        "cff:darkening-parameters=${curve}"
        "type1:no-stem-darkening=0"
        "type1:darkening-parameters=${curve}"
        "t1cid:no-stem-darkening=0"
        "t1cid:darkening-parameters=${curve}"
      ];

      LD_PRELOAD = "${shim}/lib/fontlab-text-shim.so";
    };
  };

  flake.modules.homeManager.desktop = { pkgs, ... }: {
    home.packages = [ (mkStatusCli pkgs) ];

    dconf.settings."org/gnome/desktop/interface" = {
      font-antialiasing = "grayscale";
      font-hinting      = "slight";
    };

    xdg.configFile."fontlab/chromium-text.conf".text = ''
      CONTRAST=0.0
      GAMMA=1.0
      FREETYPE=1
      DARKEN_PARAMS=${curve}
    '' + lib.optionalString (uiWeight > 400) ''
      UI_WEIGHT=${toString uiWeight}
      UI_VAR_FONT=${pkgs.inter}/share/fonts/truetype/InterVariable.ttf
    '';
  };
}
