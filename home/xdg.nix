let
  browser        = "helium.desktop";
  documentReader = "org.pwmt.zathura.desktop";
  imageViewer    = "swayimg.desktop";
  videoPlayer    = "mpv.desktop";
in
{
  xdg = {
    enable = true;

    mimeApps = {
      enable = true;

      defaultApplications = {
        "application/json"                  = browser;
        "application/x-extension-htm"       = browser;
        "application/x-extension-html"      = browser;
        "application/x-extension-shtml"     = browser;
        "application/x-extension-xht"       = browser;
        "application/x-extension-xhtml"     = browser;
        "application/xhtml+xml"             = browser;
        "text/html"                         = browser;
        "x-scheme-handler/about"            = browser;
        "x-scheme-handler/chrome"           = browser;
        "x-scheme-handler/ftp"              = browser;
        "x-scheme-handler/http"             = browser;
        "x-scheme-handler/https"            = browser;
        "x-scheme-handler/unknown"          = browser;

        "audio/*"                           = videoPlayer;
        "video/*"                           = videoPlayer;
        "image/*"                           = imageViewer;

        "application/pdf"                   = documentReader;

        "image/jpeg"                        = imageViewer;
        "image/png"                         = imageViewer;
        "image/gif"                         = imageViewer;
        "image/webp"                        = imageViewer;
        "image/tiff"                        = imageViewer;
        "image/x-tga"                       = imageViewer;
        "image/vnd-ms.dds"                  = imageViewer;
        "image/x-dds"                       = imageViewer;
        "image/bmp"                         = imageViewer;
        "image/vnd.microsoft.icon"          = imageViewer;
        "image/vnd.radiance"                = imageViewer;
        "image/x-exr"                       = imageViewer;
        "image/x-portable-bitmap"           = imageViewer;
        "image/x-portable-graymap"          = imageViewer;
        "image/x-portable-pixmap"           = imageViewer;
        "image/x-portable-anymap"           = imageViewer;
        "image/x-qoi"                       = imageViewer;
        "image/svg+xml"                     = imageViewer;
        "image/svg+xml-compressed"          = imageViewer;
        "image/avif"                        = imageViewer;
        "image/heic"                        = imageViewer;
        "image/jxl"                         = imageViewer;
      };
    };

    userDirs = {
      enable = true;
      createDirectories = true;
    };
  };
}
