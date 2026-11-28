{
  inputs,
  config,
  system,
  pkgs,
  ...
}:

{
  imports = [
    inputs.zen-browser.homeModules.beta
  ];

  xdg.configFile."mimeapps.list".force = true;
  xdg.configFile."xdg-desktop-portal-termfilechooser/config" = {
    force = true;
    # enable = true;
    text = ''
      [filechooser]
      cmd=${pkgs.xdg-desktop-portal-termfilechooser}/share/xdg-desktop-portal-termfilechooser/yazi-wrapper.sh
      default_dir=$HOME
      open_mode=last
      save_mode=last
    '';
    recursive = true;
  };

  xdg.mimeApps =
    let
      value = "zen-beta.desktop";
      associations = builtins.listToAttrs (
        map
          (name: {
            inherit name value;
          })
          [
            "application/x-extension-shtml"
            "application/x-extension-xhtml"
            "application/x-extension-html"
            "application/x-extension-xht"
            "application/x-extension-htm"
            "x-scheme-handler/unknown"
            "x-scheme-handler/mailto"
            "x-scheme-handler/chrome"
            "x-scheme-handler/about"
            "x-scheme-handler/https"
            "x-scheme-handler/http"
            "application/xhtml+xml"
            "application/json"
            "text/plain"
            "text/html"
          ]
      );
    in
    {
      enable = true;
      associations.added = associations;
      defaultApplications = associations;
    };
  # home.sessionVariables.DEFAULT_BROWSER = "${inputs.zen-browser.packages.${pkgs.stdenv.hostPlatform.system}.default}/bin/zen";

  programs.zen-browser = {
    enable = true;
    # sine.enable = true;
    policies =
      let
        mkExtensionSettings = builtins.mapAttrs (
          _: pluginId: {
            install_url = "https://addons.mozilla.org/firefox/downloads/latest/${pluginId}/latest.xpi";
            installation_mode = "force_installed";
          }
        );

        mkLockedAttrs = builtins.mapAttrs (
          _: value: {
            Value = value;
            Status = "locked";
          }
        );
      in
      {
        AutofillAddressEnabled = false;
        AutofillCreditCardEnabled = false;
        DisableAppUpdate = true;
        DisableFeedbackCommands = true;
        DisableFirefoxStudies = true;
        DisablePocket = true;
        DisableTelemetry = true;
        DontCheckDefaultBrowser = true;
        NoDefaultBookmarks = true;
        OfferToSaveLogins = false;
        SkipTermsOfUse = true;
        SearchEngines.Default = "DuckDuckGo";
        HttpsOnlyMode = "force_enabled";
        StartPage = "none";

        DNSOverHTTPS = {
          Enabled = true;
          ProviderURL = "https://dns.quad9.net/dns-query";
          Fallback = false;
          Locked = true;
        };

        SanitizeOnShutdown = {
          Cache = true;
          Cookies = true;
          FormData = true;
          History = true;
          Sessions = true;
          SiteSettings = false;
          Locked = true;
        };

        EnableTrackingProtection = {
          Value = true;
          Locked = true;
          Cryptomining = true;
          Fingerprinting = true;
          EmailTracking = true;
          Category = "strict";
        };

        ExtensionSettings = mkExtensionSettings {
          "{3579f63b-d8ee-424f-bbb6-6d0ce3285e6a}" = "chameleon-ext";
          "sponsorBlocker@ajay.app" = "sponsorblock";
          "addon@darkreader.org" = "darkreader";
          "uBlock0@raymondhill.net" = "ublock-origin";
          # "{d7742d87-e61d-4b78-b8a1-b469842139fa}" = "vimium-ff";
        };

        Preferences = mkLockedAttrs {
          "browser.tabs.unloadOnLowMemory" = true;
          "browser.low_commit_space_threshold_percent" = 100; # Make memory management aggressive; no wasteful memory usage
          "browser.tabs.warnOnClose" = false; # Remove annoying warning
          "browser.ctrlTab.sortByRecentlyUsed" = true; # Better ctrl + tab behavior

          # Anti-fingerprinting stuff
          "privacy.resistFingerprinting" = true;
          "privacy.resistFingerprinting.randomization.canvas.use_siphash" = true;
          "privacy.resistFingerprinting.randomization.daily_reset.enabled" = true;
          "privacy.resistFingerprinting.randomization.daily_reset.private.enabled" = true;
          "privacy.resistFingerprinting.block_mozAddonManager" = true;
          "privacy.spoof_english" = 1;

          # Turn off geolocation features
          "geo.enabled" = false;
          "geo.provider.use_geoclue" = false;

          "browser.newtabpage.activity-stream.showSponsored" = false;
          "browser.newtabpage.activity-stream.showSponsoredTopSites" = false;
          "browser.topsites.contile.enabled" = false;
          "browser.topsites.contile.endpoint" = "";
          "browser.topsites.contile.sov.enabled" = false;
          "browser.topsites.useRemoteSetting" = false;
          "browser.newtabpage.activity-stream.improvesearch.topSiteSearchShortcuts.havePinned" = "duckduckgo";
          "browser.newtabpage.activity-stream.improvesearch.topSiteSearchShortcuts.searchEngines" =
            "duckduckgo";
          "browser.partnerlink.campaign.topsites" = "";
          "browser.urlbar.sponsoredTopSites" = false;
          "browser.newtabpage.activity-stream.default.sites" = "";
          "browser.discovery.sites" = "";
          "browser.newtabpage.activity-stream.discoverystream.spocTopsitesPlacement.enabled" = false;
          "browser.newtabpage.pinned" = ''[{"url":"https://duckduckgo.com","label":"DuckDuckGo"}]'';
          "browser.discovery.enabled" = false;

          "layers.acceleration.disabled" = false;
          "layers.acceleration.force-enabled" = true;
          "gfx.webrender.all" = true;

          "extensions.getAddons.showPane" = false;
          "extensions.htmlaboutaddons.recommendations.enabled" = false;

          "browser.aboutConfig.showWarning" = false; # Remove annoying warning
          "intl.accept_languages" = "en-US, en";
          "javascript.use_us_english_locale" = true;

          # "browser.newtabpage.pinned" = false;
          "breakpad.reportURL" = "";
          "browser.tabs.crashReporting.sendReport" = false;
          "browser.crashReports.unsubmittedCheck.autoSubmit2" = false;

          "captivedetect.canonicalURL" = "";
          "network.captive-portal-service.enabled" = false;
          "network.connectivity-service.enabled" = false;
          "network.prefetch-next" = false;
          "network.dns.disablePrefetch" = false;
          "network.dns.disablePrefetchFromHTTPS" = false;
          "network.predictor.enabled" = false;
          "network.predictor.enable-prefetch" = false;

          "network.http.speculative-parallel-limit" = 0;
          "browser.places.speculativeConnect.enabled" = false;

          "security.ssl.require_safe_negotiation" = true;
          "security.tls.enable_0rtt_data" = false;
          "security.OCSP.enabled" = 1;
          "security.OCSP.require" = true;
          "security.cert_pinning.enforcement_level" = 2;
          "security.remote_settings.crlite_filters.enabled" = true;
          "security.pki.crlite_mode" = 2;
          "security.ssl.treat_unsafe_negotiation_as_broken" = true;

          "dom.security.https_only_mode" = true;
          "dom.serviceWorkers.enabled" = false;
          "dom.security.https_only_mode_send_http_background_request" = false;
          "browser.xul.error_pages.expert_bad_cert" = true;
          "browser.sessionstore.privacy_level" = 2;

          "media.peerconnection.ice.proxy_only_if_behind_proxy" = true;
          "media.peerconnection.ice.default_address_only" = true;
          "dom.disable_window_move_resize" = true;
          "browser.download.start_downloads_in_tmp_dir" = true;
          "browser.helperApps.deleteTempFileOnExit" = true;
          "browser.uitour.enabled" = false;
          "devtools.debugger.remote-enabled" = false;
          "permissions.manager.defaultsUrl" = "";

          "network.IDN_show_punycode" = true;
          "security.csp.reporting.enabled" = false;
          "browser.download.useDownloadDir" = false;
          "browser.download.manager.addToRecentDocs" = false;
          "browser.download.always_ask_before_handling_new_types" = true;
          "extensions.enabledScopes" = 5;
          "browser.link.open_newwindow.restriction" = 0;

          "browser.newtabpage.activity-stream.asrouter.userprefs.cfr.addons" = false;
          "browser.newtabpage.activity-stream.asrouter.userprefs.cfr.features" = false;

          # Get rid of annoying swipe gestures that too often mess up my page.
          "browser.gesture.swipe.left" = "";
          "browser.gesture.swipe.right" = "";

          "browser.sessionstore.restore_on_demand" = false;
          "browser.sessionstore.resume_from_crash" = false;
          "browser.sessionstore.resume_session_once" = false;
          "browser.sessionstore.max_resumed_crashes" = 0; # change to 0 TODO
          "browser.startup.page" = 0; # No restoring sessions.
        };
      };

    profiles."personal-profile" = {
      settings = {
        "zen.folders.owned-tabs-in-folder" = true; # Ensure child tabs stay in parent folders
        "zen.welcome-screen.seen" = true; # Skip annoying introduction sequence
        "zen.theme.gradient.show-custom-colors" = true; # See exact colors; more granular than zen's color wheel thing
        "zen.urlbar.behavior" = "float";
        "zen.tabs.show-newtab-vertical" = false; # Removes the new tab button, if you don't use ctrl + T, you probably don't want this.

        # Disable session storing.
        "zen.session-store.backup-file" = false;
        "zen.session-store.log" = false;
        "zen.session-store.restore-unsynced-windows" = false;
        "zen.window-sync.enabled" = false;
        "zen.ctrlTab.show-pending-tabs" = true;
        "zen.widget.linux.transparency" = true;
        "zen.workspaces.force-container-workspace" = true;

				# Ensure Personal workspace is open on boot.
				"zen.workspaces.active" = "c6de089c-410d-4206-961d-ab11f988d40a";
				"zen.workspaces.continue-where-left-off" = true;
      };

      keyboardShortcuts = [
        # Change compact mode toggle to Ctrl+Alt+C
        {
          id = "zen-compact-mode-toggle";
          key = "c";
          modifiers = {
            control = true;
            alt = true;
          };
        }

        # Disable the quit shortcut to prevent accidental closes
        {
          id = "key_quitApplication";
          disabled = true;
        }
      ];
      # Fails activation on schema changes to detect potential regressions
      # Find this in about:config or prefs.js of your profile
      # keyboardShortcutsVersion = 16;

      mods = [
        "642854b5-88b4-4c40-b256-e035532109df" # Transparent Zen
        "a5f6a231-e3c8-4ce8-8a8e-3e93efd6adec" # Cleaned URL bar
        "2317fd93-c3ed-4f37-b55a-304c1816819e" # Audio Indicator Enhanced
        "79dde383-4fe7-404a-a8e6-9be440022542" # Tidy Popup
        "e122b5d9-d385-4bf8-9971-e137809097d0" # No Top Sites
        "3ff55ba7-4690-4f74-96a8-9e4416685e4e" # Colored container tab
        "f4866f39-cfd6-4498-ab92-54213b8279dc" # Animations Plus
        "4c2bec61-7f6c-4e5c-bdc6-c9ad1aba1827" # Vertical Split Tab Groups
        "6f11c932-b992-433e-8c80-56a613cc511e" # Left close button
				"c01d3e22-1cee-45c1-a25e-53c0f180eea8" # Ghost Tabs
				"ae7868dc-1fa1-469e-8b89-a5edf7ab1f24" # Load Bar
				"803c7895-b39b-458e-84f8-a521f4d7a064" # Hide Inactive Workspaces
      ];

      containersForce = true;
      containers = {
        Personal = {
          color = "purple";
          icon = "fingerprint";
          id = 1;
        };
        Music = {
          color = "red";
          icon = "fingerprint";
          id = 2;
        };
        Career = {
          color = "yellow";
          icon = "fingerprint";
          id = 3;
        };
        Writing = {
          color = "blue";
          icon = "fingerprint";
          id = 4;
        };
      };
      spacesForce = true;
      spaces =
        let
          containers = config.programs.zen-browser.profiles."personal-profile".containers;
        in
        {
          "Personal" = {
            id = "c6de089c-410d-4206-961d-ab11f988d40a";
            position = 1000;
            container = containers."Personal".id;
            icon = "🫆";
            # spacesForce = true;
            theme = {
              type = "gradient";
              colors = [
                {
                  red = 180;
                  green = 120;
                  blue = 255;
                }
                {
                  red = 120;
                  green = 210;
                  blue = 255;
                }
              ];
            };
          };
          "Music" = {
            id = "cdd10fab-4fc5-494b-9041-325e5759195b";
            container = containers."Music".id;
            icon = "🎵";
            position = 2000;
            theme = {
              type = "gradient";
              colors = [
                {
                  red = 255;
                  green = 0;
                  blue = 0;
                }
                {
                  red = 252;
                  green = 113;
                  blue = 100;
                }
              ];
            };
          };
          "Career" = {
            id = "78aabdad-8aae-4fe0-8ff0-2a0c6c4ccc24";
            icon = "🎓";
            container = containers."Career".id;
            position = 3000;
            theme = {
              type = "gradient";
              colors = [
                {
                  red = 73;
                  green = 58;
                  blue = 0;
                }
                {
                  red = 84;
                  green = 76;
                  blue = 47;
                }
              ];
            };
          };
          "Writing" = {
            id = "78aabdad-8aae-4fe0-8ff0-2a0c6c4ccc22";
            icon = "✏️";
            container = containers."Writing".id;
            position = 4000;
            theme = {
              type = "gradient";
              colors = [
                {
                  red = 189;
                  green = 141;
                  blue = 252;
                }
                {
                  red = 222;
                  green = 141;
                  blue = 252;
                }
              ];
            };
          };
        };
    };
  };
}

