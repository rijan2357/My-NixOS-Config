{ pkgs, inputs, ... }:

let
  # Shared runtime for small scripts. Keep project-specific and interactive
  # stacks (Jupyter, Flask, pysam, ...) in project shells or PEP 723 scripts.
  scriptingPython = pkgs.python3.withPackages (ps: with ps; [
    # General-purpose scripting and data handling
    requests
    numpy
    pandas
    matplotlib
    polars
    pyarrow
    duckdb
    openpyxl
    xlsx2csv

    # Personal automation and document processing
    mutagen
    pykeepass
    pdfminer-six
    pytesseract
  ]);

  # Workflow-specific dependencies stay out of the shared scripting env.
  txt2apk = pkgs.writers.writePython3Bin "txt2apk" {
    libraries = [ pkgs.python3Packages.genanki ];

    # The source still has long lines and a trailing blank line.
    flakeIgnore = [ "E501" "W391" ];
  } (builtins.readFile "${inputs.self}/scripts/txt2apk/txt2apk.py");
in
{
  home.packages = [
    scriptingPython
    txt2apk
  ];
}
