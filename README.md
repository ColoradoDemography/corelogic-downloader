# corelogic-downloader

## Project layout

```text
corelogic-downloader/
├── data/
│   └── corelogic/
│       └── YYYY-MM-DD/        Downloaded ZIP files for that download date
│           └── extracted/     CSV files unpacked from those ZIP files
├── pull_corelogic.R        Lists or downloads files from the CoreLogic server
├── .gitignore              Keeps downloaded CoreLogic data out of Git
├── DATA_GUIDE.md           Dataset structure, coverage, and loading notes
└── README.md               Project and folder guide
```

The downloader saves ZIP files under `data/corelogic/YYYY-MM-DD/`, using the
date the files are downloaded. Extracted CSV files belong in that date's
`extracted/` subfolder. The `data/corelogic/` directory is ignored by Git so
vendor data stay local and are not committed to the repository. The R script
contains the server, remote directory, mode, and filenames to retrieve; the
password is read from the local keyring.

See [DATA_GUIDE.md](DATA_GUIDE.md) for the eight datasets' schemas, periods,
geographic coverage, and instructions for downloading, extracting, and
loading the files.