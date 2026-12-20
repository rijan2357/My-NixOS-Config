{pkgs, ...}:

{
  home.packages = with pkgs;
  let
    python-with-my-packages = python3.withPackages (ps: with ps; [
      numpy
      pandas
      matplotlib
      spyder
      spyder-kernels
      psycopg2
      pyarrow
      marimo
      duckdb
      pysam
      ipykernel
      jupyterlab
      mutagen
      genanki
      polars
      qtconsole
      openpyxl
      newick
      ete3
      pytesseract
      xlsx2csv
      flask
      sqlalchemy
      flask-sqlalchemy
      werkzeug
      flask-session
      pdfminer-six
      pyqt6
      pykeepass
    ]);
    
  in
    [
      python-with-my-packages
    ];

}
