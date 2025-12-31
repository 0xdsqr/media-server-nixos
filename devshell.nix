{ pkgs }:
{
  default = pkgs.mkShell {
    buildInputs = with pkgs; [
      nil
      nixfmt-rfc-style
      statix
    ];
  };
}
