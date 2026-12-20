{ pkgs, ... }:

let
  # R and RStudio use the same R release and package set. They need separate
  # wrappers because RStudio overrides R_LIBS_SITE internally.
  rPackageList = with pkgs.rPackages; [
    tidyverse
    languageserver
    bslib
    DT
    ggpubr
    shinyFiles
    bigsnpr
    ggExtra
    plotly
    shiny
    ape
    data_table
    ggtree
    microbenchmark
    devtools
    igraph
    argparse
    IRkernel
    shinyBS
    faraway
    reactlog
    leaps
    GA
    rlang
    viridis
    svglite
    # phylotools  # Currently broken in nixos-unstable
  ];

  rWithPackages = pkgs.rWrapper.override {
    packages = rPackageList;
  };

  rstudioWithPackages = pkgs.rstudioWrapper.override {
    packages = rPackageList;
  };
in
{
  home.packages = [
    rWithPackages
    rstudioWithPackages
  ];
}
