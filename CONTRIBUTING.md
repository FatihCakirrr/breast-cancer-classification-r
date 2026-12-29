# Contributing

Report a reproducible issue with your R version, operating system, commands, expected result and actual output. Use bundled or synthetic rows only. Never attach personal health information.

For changes, work on a topic branch and run these commands from the project root.

```sh
Rscript install.R
Rscript tests/check.R
Rscript breast-cancer-classification.R
Rscript example.R
```

Keep held-out labels out of preprocessing and tuning. Add a regression check for any metric change and explain changes to the positive class, folds or threshold. Refresh the English and Turkish documentation when behavior changes. For UI changes, verify narrow screens, threshold changes and both downloads. Exclude generated results and credentials from commits.
