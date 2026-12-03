# Command for `py_require` for `harnet`

Declares the Python packages `harnet` needs: `actipy` (reading device
files and processing), `torch`, `numpy`, `pandas` and `scipy`. The
models themselves are downloaded by `torch.hub` when first loaded.

## Usage

``` r
py_require_harnet(...)
```

## Arguments

- ...:

  arguments to pass to
  [`reticulate::py_require()`](https://rstudio.github.io/reticulate/reference/py_require.html)

## Value

The result of
[`reticulate::py_require()`](https://rstudio.github.io/reticulate/reference/py_require.html),
invisibly.
