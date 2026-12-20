{ pkgs, ... }:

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
    genanki
    pykeepass
    pdfminer-six
    pytesseract
  ]);
in
{
  home.packages = [ scriptingPython ];
}
