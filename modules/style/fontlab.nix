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

    buildPhase = ''
      runHook preBuild
      make -C chromium
      runHook postBuild
    '';

    installPhase = ''
      runHook preInstall
      install -Dm755 chromium/fontlab-text-shim.so $out/lib/fontlab-text-shim.so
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
