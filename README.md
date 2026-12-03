
<!-- README.md is generated from README.Rmd. Please edit that file -->

# harnet

<!-- badges: start -->

[![R-CMD-check](https://github.com/jhuwit/harnet/actions/workflows/R-CMD-check.yaml/badge.svg)](https://github.com/jhuwit/harnet/actions/workflows/R-CMD-check.yaml)
[![Codecov test
coverage](https://codecov.io/gh/jhuwit/harnet/graph/badge.svg)](https://app.codecov.io/gh/jhuwit/harnet)
<!-- badges: end -->

`harnet` runs the self-supervised `harnet5`, `harnet10` and `harnet30`
models from
[OxWearables/ssl-wearables](https://github.com/OxWearables/ssl-wearables)
([Yuan et al. 2024](https://doi.org/10.1038/s41746-024-01062-3)) on
wrist-worn accelerometer data from R. It reads device files (`.cwa`,
`.gt3x`, `.bin`), CSV, pickle or parquet files, or a `data.frame`, and
returns features (embeddings) and classifier outputs for each 5, 10 or
30 second window.

These are the models that `actinet`, `asleep` and `stepcount` build on:
they all load `OxWearables/ssl-wearables` at tag `v1.0.0` through
`torch.hub`, as `harnet` does, so the downloaded models are shared.

## What the models give you

Only the **feature extractor** is pretrained (self-supervised, on
700,000 person-days of UK Biobank data). The classifier head on top of
it is randomly initialised upstream, so:

- `features` (1024 per window; 512 for `harnet5`) are meaningful, and
  can be used for clustering or to train your own model;
- `logits`/`probabilities` are only meaningful for a model fine-tuned on
  a labelled task, loaded with `hn_load_model(weights_path = )`.

## Same results for every input type

The same recording gives **identical** results whether it is given as a
device file, a CSV, a pickle or a `data.frame` (passed directly to
Python or through a CSV). Every input is read without processing into
the same raw data (clock times, `float32` `x`, `y`, `z`, and
`temperature` if present), and then goes through one `actipy` pipeline,
in the order `actipy.read_device()` uses:

1.  quality control (fixing non-increasing time stamps)
2.  low-pass filter (off by default, as in `actinet`)
3.  gravity calibration
4.  non-wear detection
5.  resampling to 30 Hz
6.  `start_time`/`end_time`, then windows and the model.

Other tools have differed by input type: `actipy.process()`, which they
use for CSV files, skips the quality control that `actipy.read_device()`
runs, and `asleep` filtered CSVs differently from device files. Times
are kept as clock times at microsecond precision in both the direct and
the CSV route, so `data.frame` times are not shifted by time zones.

Two things must match for results to match:

- **temperature**: gravity calibration uses `temperature` when it is
  there. Include it in your CSV/`data.frame`, or use
  `use_temperature = FALSE`.
- **sample rate**: a device file’s comes from its header; for other
  inputs it is inferred from the time stamps unless you give
  `sample_rate` (or set `attr(df, "sample_rate")`).

## Installation

``` r
# install.packages("remotes")
remotes::install_github("jhuwit/harnet")
```

When loaded, `harnet` declares its Python requirements with
`reticulate::py_require()` (`actipy`, `torch`, `numpy`, `pandas`,
`scipy`), and `reticulate` installs them with `uv` the first time.
Reading device files needs Java.

``` r
library(harnet)
harnet_check()
#> [1] TRUE
harnet_versions()
#>    torch   actipy   pandas    numpy    scipy 
#>  "2.2.2"  "3.8.3"  "3.0.6" "1.26.4" "1.17.1"
```

To use your own Python environment instead, install those modules into
it and point `reticulate` at it before loading `harnet`, e.g.
`Sys.setenv(RETICULATE_PYTHON = "/path/to/python")`.

## Usage

### A file

``` r
file = system.file("extdata/P30_wrist100.csv.gz", package = "harnet")
out = harnet(file, epoch_len = 30, device = "cpu", verbose = FALSE)
#> 131 Weights loaded
out
#> harnet30 result: 61 windows (60 valid), 1024 features
head(out$epochs[, c("time", "valid")])
#>                  time valid
#> 1 2019-07-22 14:34:45  TRUE
#> 2 2019-07-22 14:35:15  TRUE
#> 3 2019-07-22 14:35:45  TRUE
#> 4 2019-07-22 14:36:15  TRUE
#> 5 2019-07-22 14:36:45  TRUE
#> 6 2019-07-22 14:37:15  TRUE
dim(out$features)
#> [1]   61 1024
out$features[1:3, 1:5]
#>      feature_0001 feature_0002 feature_0003 feature_0004 feature_0005
#> [1,]    1.2110497            0            0   0.06736282     1.322071
#> [2,]    0.9955420            0            0   0.00000000     1.434339
#> [3,]    0.5681403            0            0   0.18011540     1.537484
```

`out$info` holds what `actipy` reports about the data and processing:

``` r
str(out$info[c("SampleRate", "SampleRateSource", "ResampleRate",
               "WearTime(days)", "CalibOK", "NonwearTime(days)")])
#> List of 6
#>  $ SampleRate       : num 100
#>  $ SampleRateSource : chr "inferred"
#>  $ ResampleRate     : num 30
#>  $ WearTime(days)   : num 0.0208
#>  $ CalibOK          : int 0
#>  $ NonwearTime(days): num 0
```

### A `data.frame`

``` r
df = readr::read_csv(file, show_col_types = FALSE)
head(df)
#> # A tibble: 6 × 4
#>   time                         x      y      z
#>   <dttm>                   <dbl>  <dbl>  <dbl>
#> 1 2019-07-22 14:34:45.890 -0.735 -0.274 -0.481
#> 2 2019-07-22 14:34:45.900 -0.591 -0.330 -0.466
#> 3 2019-07-22 14:34:45.910 -0.468 -0.496 -0.529
#> 4 2019-07-22 14:34:45.920 -0.389 -0.750 -0.670
#> 5 2019-07-22 14:34:45.930 -0.369 -1.00  -0.949
#> 6 2019-07-22 14:34:45.940 -0.371 -1.17  -1.36
model = hn_load_model(epoch_len = 30, device = "cpu", verbose = FALSE)
#> 131 Weights loaded
out_direct = harnet(df, model = model, verbose = FALSE)
out_csv = harnet(df, model = model, pass_method = "csv", verbose = FALSE)
identical(out$features, out_direct$features)
#> [1] TRUE
identical(out$features, out_csv$features)
#> [1] TRUE
```

Loading the model once with `hn_load_model()` and passing it as `model`
avoids reloading it for each file. A vector or list of
files/`data.frame`s gives a list of results, using one model.

### Options

All of `actipy`’s processing options are passed through:

``` r
harnet(
  file,
  epoch_len = 10,                  # 5, 10 or 30 seconds
  sample_rate = 100,               # else header/inferred/attr(file, "sample_rate")
  lowpass_hz = 20,                 # NULL (default) for no filter
  calibrate_gravity = TRUE,
  calibration_stdtol_min = 0.02,   # as in actinet
  calibrate_gravity_kwargs = list(calib_cube = 0.3),
  detect_nonwear = TRUE,
  flag_nonwear_kwargs = list(patience = "90m", window = "10s"),
  resample_hz = 30,                # or "uniform", then windows are interpolated
  start_time = "2019-07-22 14:40:00",
  end_time = "2019-07-22 15:00:00",
  csv_txyz = c("time", "x", "y", "z"),
  csv_date_format = "%Y-%m-%d %H:%M:%S.%f",
  window_origin = "start",         # or "start_day" to align windows to midnight
  batch_size = 512,
  device = "cpu",                  # NULL: cuda/mps if available
  model_args = list(class_num = 5, weights_path = "my_finetuned.pt")
)
```

`py_harnet()` takes the same arguments and runs `harnet()` in a separate
R process, so `torch` does not stay loaded in your session.

### Models and weights

``` r
# torch.hub download of ssl-wearables at v1.0.0 (cached afterwards)
model = hn_load_model(epoch_len = 10, class_num = 5)
hn_model_info(model)

# use a local clone of ssl-wearables, no download
model = hn_load_model(epoch_len = 10, repo_dir = "~/ssl-wearables")

# download just the checkpoint (with MD5 check) and use it
ckpt = hn_download_model(epoch_len = 10)
model = hn_load_model(epoch_len = 10, checkpoint_path = ckpt)
```

## Licence

The `harnet` R package is MIT licensed. The `ssl-wearables` code and
model weights it downloads are licensed by the University of Oxford
under its [Academic Use
Licence](https://github.com/OxWearables/ssl-wearables/blob/main/LICENSE.md);
by downloading them you agree to its terms.

## Citation

See [CITATION.md](CITATION.md).
