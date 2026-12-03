# Changelog

## harnet 0.1.0

- Initial version, adapted from the `actinet` R package.
- [`harnet()`](https://jhuwit.github.io/harnet/reference/harnet.md) runs
  `harnet5`, `harnet10` or `harnet30` from OxWearables/ssl-wearables
  (tag `v1.0.0`, as used by `actinet`, `asleep` and `stepcount`) on
  device files (`.cwa`, `.gt3x`, `.bin`), CSV, pickle or parquet files,
  or a `data.frame`, and returns window features and classifier outputs.
- All input types are read without processing and then go through one
  identical `actipy` pipeline (quality control, low-pass filter, gravity
  calibration, non-wear detection, resampling to 30 Hz), so a device
  file, a CSV and a `data.frame` of the same recording give the same
  results.
- A `data.frame` can be passed to Python directly as NumPy arrays
  (`pass_method = "direct"`) or through a CSV (`pass_method = "csv"`);
  both use the same microsecond clock times.
- [`hn_load_model()`](https://jhuwit.github.io/harnet/reference/hn_load_model.md),
  [`hn_download_model()`](https://jhuwit.github.io/harnet/reference/hn_download_model.md)
  load the models and weights;
  [`py_harnet()`](https://jhuwit.github.io/harnet/reference/py_harnet.md)
  runs [`harnet()`](https://jhuwit.github.io/harnet/reference/harnet.md)
  in a separate R process.
