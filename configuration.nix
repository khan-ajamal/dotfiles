{ lib, pkgs, user, android, mise, appdir, ... }:

let
	# Install this cask onto the bulk store instead of /Applications. appdir only
	# moves the app bundle, so it is worth it for the few big ones. For Android
	# Studio the ~2GB bundle is the small half - the SDK, AVD images and Gradle
	# caches are the tens of gigabytes, and the environment variables below steer
	# those.
	offInternalDrive = name:
		if appdir == null
		then name
		else { inherit name; args.appdir = appdir; };
in

{
	# Determinate already manges the Nix daemon, so nix-darwin shouldn't
	nix.enable = false;

	nixpkgs.config.allowUnfree = true;
	nixpkgs.hostPlatform = "aarch64-darwin";

	system.primaryUser = user;
	users.users.${user} = {
		home = "/Users/${user}";
	};

	# home.nix sets the same variables for shells. Apps opened from the Dock or
	# Spotlight are started by launchd, which never sources a shell profile, so
	# they need registering here too. Without it, an emulator created in Android
	# Studio's Device Manager lands in ~/.android/avd on the internal drive -
	# exactly what bulkStore exists to avoid. The same goes for an editor that
	# runs mise and would otherwise install tools under ~/.local/share/mise.
	#
	# This is an agent rather than `launchd.user.envVariables`, which nix-darwin
	# implements as a bare `launchctl setenv` inside the activation script. The
	# boot-time activation daemon (org.nixos.activate-system) only runs the
	# checks, etc and keyboard activation scripts - not the launchd section - so
	# those setenv calls happen on `darwin-rebuild switch` and never again, and
	# the values were gone by the next restart. RunAtLoad re-runs them at every
	# login, and activation loads the agent, so a rebuild still applies them
	# without logging out.
	launchd.user.agents.bulk-store-env = {
		script = lib.concatLines (
			lib.mapAttrsToList
				(name: value: "/bin/launchctl setenv ${name} ${lib.escapeShellArg value}")
				(android.env // mise.env)
		);
		serviceConfig.RunAtLoad = true;
	};

	programs.zsh = {
		enable = true;
		enableCompletion = false;
	};

	# Ghostty embeds Symbols Nerd Font, so the starship language glyphs already
	# render there. Installing it system-wide means they survive a move to any
	# other terminal instead of degrading to tofu boxes.
	fonts.packages = [ pkgs.nerd-fonts.symbols-only ];
	# It is not a version of nix-darwin — it's a marker of which release you first set this machine up under. Some settings changed defaults over time in ways that would break existing systems, so nix-darwin keys those behaviors off this number. Set it once at install, then leave it alone forever. Bumping it later can silently change how things behave.
	system.stateVersion = 6;

	system.defaults = {
		NSGlobalDomain = {
			AppleInterfaceStyle = "Dark";
			AppleShowAllExtensions = true;
			NSDocumentSaveNewDocumentsToCloud = false;
		};
		dock = {
			autohide = true;
			tilesize = 36;
			magnification = true;
			largesize = 64;
			persistent-apps = [
				{
					app = "/System/Applications/App Store.app";
				}
				{
					app = "/System/Applications/System Settings.app";
				}
				{
					app = "/Applications/Ghostty.app";
				}
				{
					app = "/Applications/Obsidian.app";
				}
				{
					app = "/Applications/Visual Studio Code.app";
				}
				{
					app = "/Applications/Google Chrome.app";
				}
			];
			show-recents = false;
		};
		finder = {
			FXRemoveOldTrashItems = true;
			ShowExternalHardDrivesOnDesktop = false;
			ShowPathbar = true;
			FXPreferredViewStyle = "Nlsv";
			ShowStatusBar = true;
			_FXEnableColumnAutoSizing = true;
			_FXSortFoldersFirst = true;
			_FXSortFoldersFirstOnDesktop = true;
			FXDefaultSearchScope = "SCcf";
			_FXShowPosixPathInTitle = true;
		};

		controlcenter.BatteryShowPercentage = true;
		trackpad.Clicking = true;
	};
	nix-homebrew = {
		enable = true;
		autoMigrate = true;
		inherit user;
	};

	homebrew = {
		enable = true;
	    	onActivation.cleanup = "uninstall";
	    	onActivation.autoUpdate = true;
		onActivation.upgrade = true;
		# brew bundle hides install output by default, so big cask downloads
		# look stuck. --verbose shows download progress.
		onActivation.extraFlags = [ "--verbose" ];
		enableZshIntegration = true;

		# MongoDB ships its tools from its own tap, not homebrew-core.
		taps = [ "mongodb/brew" ];

		brews = [
			"cocoapods"
			"gh"
			# Controls external monitors (brightness, volume, input) over DDC.
			"m1ddc"
			# mongodump, mongorestore, mongoexport, mongoimport and friends.
			"mongodb/brew/mongodb-database-tools"
		];

		casks = [
			"google-chrome"
			"ghostty"
			"claude-code"
			"codex"
			"obsidian"
			"visual-studio-code"

			# Google Cloud CLI: gcloud, gsutil, bq. A cask rather than nixpkgs'
			# google-cloud-sdk, so `gcloud components install` can still write
			# to its own install dir instead of the read-only nix store.
			"gcloud-cli"

			# API client. Collections are plain .bru files on disk, so they
			# live in the project repo instead of a vendor cloud account.
			(offInternalDrive "bruno")

			# Docker Desktop's replacement: same `docker` and `docker compose`
			# CLIs, a fraction of the idle RAM, and bind mounts that are fast
			# enough to run a node_modules-heavy project out of. Free for
			# personal use; a paid licence starts at commercial use.
			"orbstack"

			# Expo Android builds. Expo pins Zulu 17 specifically, since Gradle
			# needs a JDK 17. Its .pkg always lands in /Library/Java and cannot be
			# relocated, but that is only ~330MB.
			"zulu@17"
			(offInternalDrive "android-studio")
		];
	};
}
