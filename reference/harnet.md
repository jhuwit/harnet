# Run a `harnet` Model on Accelerometer Data

Reads accelerometer data, processes it, splits it into
`epoch_len`-second windows at 30 Hz and runs `harnet5`, `harnet10` or
`harnet30` from <https://github.com/OxWearables/ssl-wearables>,
returning the self-supervised features (embeddings) and classifier
outputs per window.

## Usage

``` r
harnet(
  file,
  epoch_len = 30,
  model = NULL,
  model_args = list(),
  sample_rate = NULL,
  pass_method = c("direct", "csv"),
  lowpass_hz = NULL,
  calibrate_gravity = TRUE,
  detect_nonwear = TRUE,
  resample_hz = 30,
  start_first_complete_minute = FALSE,
  calibration_stdtol_min = NULL,
  calibrate_gravity_kwargs = NULL,
  flag_nonwear_kwargs = NULL,
  start_time = NULL,
  end_time = NULL,
  csv_txyz = c("time", "x", "y", "z"),
  csv_txyz_idxs = NULL,
  csv_start_row = 1,
  csv_date_format = NULL,
  use_temperature = TRUE,
  min_window_fraction = 0.5,
  window_origin = c("start", "start_day", "epoch"),
  batch_size = 128,
  device = NULL,
  return_features = TRUE,
  return_logits = TRUE,
  verbose = TRUE
)
```

## Arguments

- file:

  a file path (`.cwa`, `.gt3x`, `.bin` device files, `.csv`, `.pkl` or
  `.parquet`, optionally compressed) or a `data.frame` with a time
  column (`time`, `HEADER_TIMESTAMP` or `HEADER_TIME_STAMP`) and `x`,
  `y`, `z` in g, and optionally `temperature`. A list or vector of these
  gives a list of results.

- epoch_len:

  window length in seconds: 30, 10 or 5.

- model:

  a model from
  [`hn_load_model()`](https://jhuwit.github.io/harnet/reference/hn_load_model.md).
  If `NULL`, one is loaded with `epoch_len`, `device` and `model_args`.

- model_args:

  a named list of arguments passed to
  [`hn_load_model()`](https://jhuwit.github.io/harnet/reference/hn_load_model.md)
  when `model` is `NULL`, e.g.
  `list(class_num = 5, weights_path = ...)`.

- sample_rate:

  sample rate of the data in Hz (need not be an integer). If `NULL`,
  `attr(file, "sample_rate")` is used if set, otherwise the device
  header (device files) or an estimate from the time stamps.

- pass_method:

  how a `data.frame` is given to Python: `"direct"` (the default) gives
  the columns to Python as NumPy arrays that point at R's memory (no
  copy); `"csv"` writes a temporary CSV with
  [`hn_write_csv()`](https://jhuwit.github.io/harnet/reference/hn_rename_data.md),
  which needs more time, disk and some more memory. Both give the same
  results. Peak memory beyond the `data.frame` is about 110 bytes per
  sample plus about 0.5 GB (see the README).

- lowpass_hz:

  cut-off frequency (Hz) of a Butterworth low-pass filter, or `NULL` for
  none (the default, as in `actinet`).

- calibrate_gravity:

  perform gravity calibration (van Hees et al. 2014).

- detect_nonwear:

  flag non-wear periods (long stationary periods) as missing; windows
  with missing data are not given to the model.

- resample_hz:

  sample rate to resample to. The default, 30, is the rate the models
  use. `"uniform"` resamples to `sample_rate`, and windows are then
  interpolated to 30 Hz (as in `actinet`).

- start_first_complete_minute:

  start resampled data at the first complete minute.

- calibration_stdtol_min:

  minimum standard deviation tolerance (g) for stationary periods in
  calibration (`stdtol_min`); added to `calibrate_gravity_kwargs`.

- calibrate_gravity_kwargs, flag_nonwear_kwargs:

  named lists of other arguments for
  `actipy.processing.calibrate_gravity` (e.g. `calib_cube`, `stdtol`,
  `window`) and `actipy.processing.flag_nonwear` (e.g.
  `patience = "90m"`, `window = "10s"`, `stdtol`).

- start_time, end_time:

  only keep data between these clock times (character, e.g.
  `"2024-01-01 12:00:00"`), applied after calibration and non-wear
  detection.

- csv_txyz:

  column names for time, x, y, z in a CSV file.

- csv_txyz_idxs:

  column indices (0-indexed) for time, x, y, z in a CSV file; overrides
  `csv_txyz`.

- csv_start_row:

  row number of the CSV header (1 is the first row).

- csv_date_format:

  format of CSV time stamps (Python `strftime` codes, e.g.
  `"%Y-%m-%d %H:%M:%S.%f"`). If `NULL`, it is inferred.

- use_temperature:

  use a `temperature` column, if present, in gravity calibration.

- min_window_fraction:

  windows with more than this fraction of the expected samples are
  wrap-padded; shorter windows are missing.

- window_origin:

  origin of the windows, passed to `pandas` `resample(origin = )`:
  `"start"` (first sample, as `actinet`), `"start_day"` (midnight) or
  `"epoch"`.

- batch_size:

  number of windows per model batch; it bounds the memory used by the
  model. On a CPU, larger batches were not faster.

- device:

  `torch` device; see
  [`hn_load_model()`](https://jhuwit.github.io/harnet/reference/hn_load_model.md).

- return_features, return_logits:

  return the features and the classifier outputs.

- verbose:

  print progress messages.

## Value

A list (of class `harnet_result`) with

- `epochs`:

  a `data.frame` with one row per window: `time`, `clock_time`, `valid`
  (whether the model was run), and `logit_*` and `prob_*` columns if
  `return_logits`.

- `features`:

  a matrix of features, one row per window (`NA` if not valid), with
  1024 columns (512 for `harnet5`).

- `logits`, `probabilities`:

  matrices of classifier outputs and their softmax.

- `info`:

  information about the data and processing from `actipy`.

- `epoch_len`, `tz`, `args`:

  settings used.

## Same results for every input type

A device file, a CSV file, a pickle file and a `data.frame` (passed
directly or through a CSV) of the same recording give the same results.
Each input is read into the same raw data (clock times, `float32` `x`,
`y`, `z` and, if present, `temperature`), with no processing during
reading, and then goes through exactly the same steps, in the same order
as `actipy.read_device()`: quality control (fixing non-increasing
times), low-pass filter, gravity calibration, non-wear detection and
resampling. (`actipy.process()`, which tools such as `actinet` use for
CSV files, skips the quality control step that `actipy.read_device()`
runs.)

Gravity calibration uses `temperature` when it is present, so a CSV or
`data.frame` without it will only match a device file if
`use_temperature = FALSE`. The sample rate of a device file comes from
its header; for other inputs it is inferred from the time stamps unless
`sample_rate` (or `attr(file, "sample_rate")`) is given.

## Times

Accelerometers record clock (wall) time. Times are kept as clock times
throughout: for a `data.frame`, `time` is converted to the clock time in
its own time zone; results are returned in that time zone. For files,
the returned `time` is the clock time labelled `"UTC"`. `clock_time`
gives the same times as character strings.

## The classifier head

Only the feature extractor is pretrained upstream; the classifier head
is randomly initialised (see
[`hn_load_model()`](https://jhuwit.github.io/harnet/reference/hn_load_model.md)).
Unless the model was loaded with fine-tuned `weights_path`, use
`features`, not `logits` or `probabilities`.

## Examples

``` r
# \donttest{
file = system.file("extdata/P30_wrist100.csv.gz", package = "harnet")
if (harnet_check()) {
  out = harnet(file, epoch_len = 30, device = "cpu")
  dim(out$features)
  head(out$epochs)
}
#> Downloading uv...
#> Done!
#>                  time                 clock_time valid    logit_0    logit_1
#> 1 2019-07-22 14:34:45 2019-07-22 14:34:45.890000  TRUE  -5.692308  -1.055792
#> 2 2019-07-22 14:35:15 2019-07-22 14:35:15.890000  TRUE -11.968362 -14.594328
#> 3 2019-07-22 14:35:45 2019-07-22 14:35:45.890000  TRUE  -7.107141  -5.781915
#> 4 2019-07-22 14:36:15 2019-07-22 14:36:15.890000  TRUE  -9.060368   8.216219
#> 5 2019-07-22 14:36:45 2019-07-22 14:36:45.890000  TRUE  -7.811465  -4.106920
#> 6 2019-07-22 14:37:15 2019-07-22 14:37:15.890000  TRUE -13.142937  12.408528
#>         prob_0     prob_1
#> 1 9.598377e-03 0.99040162
#> 2 9.325141e-01 0.06748587
#> 3 2.099500e-01 0.79004999
#> 4 3.139596e-08 0.99999997
#> 5 2.402024e-02 0.97597976
#> 6 8.000916e-12 1.00000000
# }
```
