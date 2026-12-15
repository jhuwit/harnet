# Command for `py_require` for `harnet`

Declares the Python packages `harnet` needs for prediction: `actipy`
(reading device files and processing), `torch`, `numpy`, `pandas` and
`scipy`. The models themselves are downloaded by `torch.hub` when first
loaded. Nothing for training is installed.

## Usage

``` r
py_require_harnet(...)

harnet_python_packages(platform = harnet_platform())

harnet_python_version(platform = harnet_platform())
```

## Arguments

- ...:

  arguments to pass to
  [`reticulate::py_require()`](https://rstudio.github.io/reticulate/reference/py_require.html)

- platform:

  one of `"arm_mac"`, `"intel_mac"`, `"windows"` or `"linux"`; by
  default, the platform of the running R.

## Value

The result of
[`reticulate::py_require()`](https://rstudio.github.io/reticulate/reference/py_require.html),
invisibly.

## Details

Requirements are left unpinned so that `uv` installs the newest versions
that the platform has wheels for, with these exceptions, chosen from the
architecture of the running R (`R.version$arch`), since Python must
match it:

- Apple Silicon (arm64) macOS:

  no constraints: the newest `torch`, `numpy` (2.x) and Python.

- Intel (x86_64) macOS, including R under Rosetta:

  the last `torch` built for Intel Macs is 2.2.x, which needs
  `numpy < 2` and has wheels only for Python 3.8-3.12, so
  `torch>=2.2,<2.3`, `numpy<2` and Python `<3.13` are requested.

- Windows, Linux:

  no constraints.

Any requirement can be overridden, before `harnet` is loaded, with the
options (or environment variables) `harnet.torch` (`HARNET_TORCH`),
`harnet.numpy` (`HARNET_NUMPY`), `harnet.actipy` (`HARNET_ACTIPY`) and
`harnet.python_version` (`HARNET_PYTHON_VERSION`), e.g.
`options(harnet.torch = "torch==2.8.0")`.

## Examples

``` r
harnet_python_packages()
#> [1] "actipy>=3.8.3" "torch"         "numpy"         "pandas"       
#> [5] "scipy"        
harnet_python_version()
#> [1] ">=3.10"
```
