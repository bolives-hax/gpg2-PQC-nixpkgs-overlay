{
  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixpkgs-unstable";

    # live hashes are hardcoded because these things shouldn't change, if for
    # whatever reason they do feel free to uncomment the original url and run "nix flake update'
    # but of course this would download something other than what I used here and I think
    # the implilcations of that are clear ....

    gnupg_2_5_5Src = {
      #url = "https://www.gnupg.org/ftp/gcrypt/gnupg/gnupg-w32-2.5.5_20250307.tar.xz";
      url = "https://www.gnupg.org/ftp/gcrypt/gnupg/gnupg-w32-2.5.5_20250307.tar.xz?narHash=sha256-+gAFpFTn2E9RdOb3xwapLWE24Pw7XY1lh2pUysyt2Ps=";
      flake = false;
    };

    libgcrypt_1_11Src = {
      #url = "https://www.gnupg.org/ftp/gcrypt/libgcrypt/libgcrypt-1.11.0.tar.bz2";
      url = "https://www.gnupg.org/ftp/gcrypt/libgcrypt/libgcrypt-1.11.0.tar.bz2?narHash=sha256-EwZuhH5Bhw8U8rSP9hZasVtzDcaLgpjLCpDirXYLI+E=";
      flake = false;
    };
  };
  outputs =
    {
      self,
      nixpkgs,
      gnupg_2_5_5Src,
      libgcrypt_1_11Src,
    }:
    let
    	systems = nixpkgs.lib.systems.flakeExposed;
    	forAllSystems = nixpkgs.lib.genAttrs systems;
    in
    {
      overlays.default = self: super: {
        gnupg =
          (super.gnupg.override (old: {
            libgcrypt = (
              old.libgcrypt.overrideAttrs 
                {
                  version = "1.11.0";
                  src = libgcrypt_1_11Src;
                }
              
            );
          })).overrideAttrs
            
              {
                src = gnupg_2_5_5Src;
                version = "2.5.5";
                patches = [
                ];
              }
            ;
      };
      packages = forAllSystems ( system: let
      	pkgs = import nixpkgs { overlays = [ self.overlays.default]; inherit system; };
      in with pkgs; {
      	# directly expose the packages in case one only wishes to obtain
	# the dynamically/statically linked binary
	# without importing the module some place + github artifacts :3

	default = gnupg;
      	gpg = gnupg;
      	gpg-minimal = gnupg.override {
		enableMinimal = true;
	};
	gpg-static-no-tpm = pkgsStatic.gnupg.override {
		# wont compile statically against musl with Tpm functionality
		withTpm2Tss = false;
		# V will disable tmp2 as well along with a bunch of other
		# things that may cause issues like openldap
		#enableMinimal = true;
	};

	# cross compiliation fun  !! 
	# (there are better approaches to this but I just wanted to showcase nix's
	#  cross compilation abilities and torture my arm servers a little)
	# x86
	cross-gpg-x86_64 = pkgs.pkgsCross.gnu64.gnupg;
	cross-gpg-x86_64-static = pkgs.pkgsCross.musl64.pkgsStatic.gnupg.override { withTpm2Tss = false; };

	# its quite unlikely that you have an arm host where
	# youd build this natively on but rather a phone or
	# sth and in this case static is more useful
	cross-gpg-aarch64-static = pkgs.pkgsCross.aarch64-multiplatform-musl.pkgsStatic.gnupg.override { withTpm2Tss = false; };

	# riscv64
	cross-gpg-riscv64-static  = pkgs.pkgsCross.riscv64-musl.pkgsStatic.gnupg.override { withTpm2Tss = false; };

	# extra s390x
	cross-gpg-s390x-minimal-static = pkgs.pkgsCross.s390x.pkgsStatic.gnupg.override { withTpm2Tss = false; enableMinimal = true; };
      });
   };
}
