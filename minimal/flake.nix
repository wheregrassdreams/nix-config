{
  inputs = {
    nixpkgs.url = "path:/nix/store/43jk2n1njqk5hqb043r6rhjriav6fyb2-source";
    home-manager = {
      url = "path:/nix/store/319i4q5z122273vca0gjxwd1q77gavql-source";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    { nixpkgs, home-manager, ... }:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs { inherit system; };
    in
    {
      homeConfigurations.test = home-manager.lib.homeManagerConfiguration {
        inherit pkgs;
        modules = [ ./test-home.nix ];
      };
    };
}
