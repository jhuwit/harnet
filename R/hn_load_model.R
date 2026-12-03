hn_epoch_lengths = c(30L, 10L, 5L)

hn_check_epoch_len = function(epoch_len) {
  epoch_len = as.integer(epoch_len[1])
  if (!epoch_len %in% hn_epoch_lengths) {
    stop("epoch_len must be one of 5, 10, or 30 (seconds)")
  }
  epoch_len
}

# Checkpoint file in OxWearables/ssl-wearables (model_check_point/)
hn_checkpoint = function(epoch_len) {
  switch(
    as.character(hn_check_epoch_len(epoch_len)),
    "5" = "mtl_5_best.mdl",
    "10" = "mtl_best.mdl",
    "30" = "mtl_30_best.mdl"
  )
}

hn_model_md5 = function(epoch_len) {
  switch(
    as.character(hn_check_epoch_len(epoch_len)),
    "5" = "15f85f2d1f09e1ea4c8750f305a292cd",
    "10" = "4006ded528fca98839c424c03812b41b",
    "30" = "0e209366d6a5c15d1f2119fc846bb5b2"
  )
}

#' Default `ssl-wearables` Repository and Version
#'
#' The models are loaded with `torch.hub` from the
#' <https://github.com/OxWearables/ssl-wearables> repository at tag
#' `v1.0.0`, the same tag the `actinet`, `asleep` and `stepcount` Python
#' packages use, so the `torch.hub` cache can be shared with them.  Its
#' weights and `hubconf.py` are identical to the latest commit.
#'
#' @return A character string
#' @export
#' @examples
#' hn_hub_repo()
#' hn_hub_ref()
hn_hub_repo = function() {
  "OxWearables/ssl-wearables"
}

#' @export
#' @rdname hn_hub_repo
hn_hub_ref = function() {
  "v1.0.0"
}

hn_python_dir = function() {
  system.file("python", package = "harnet", mustWork = TRUE)
}

#' Import the `harnet` Python Pipeline
#'
#' @param convert passed to [reticulate::import_from_path()]
#'
#' @return The Python module in `inst/python/harnet_pipeline.py`
#' @export
hn_pipeline = function(convert = FALSE) {
  reticulate::import_from_path(
    "harnet_pipeline",
    path = hn_python_dir(),
    convert = convert,
    delay_load = FALSE
  )
}

#' Load a `harnet` Model
#'
#' Loads `harnet5`, `harnet10` or `harnet30` from
#' <https://github.com/OxWearables/ssl-wearables> with `torch.hub`.
#'
#' @details
#' The pretrained weights are for the self-supervised **feature extractor**
#' only.  Upstream, the `classifier` head (two linear layers with
#' `class_num` outputs) is randomly initialised and must be trained on a
#' downstream task, so the `logits` from a model without `weights_path` are
#' not meaningful class predictions; the features are.  Use `weights_path`
#' to load a fine-tuned model.
#'
#' The `ssl-wearables` code and weights are under the University of Oxford
#' Academic Use Licence; see
#' <https://github.com/OxWearables/ssl-wearables/blob/main/LICENSE.md>.
#'
#' @param epoch_len length of the window, in seconds: 30, 10 or 5,
#' for `harnet30`, `harnet10` and `harnet5`.  The models take 30 Hz data,
#' i.e. 900, 300 or 150 samples per axis.
#' @param class_num number of outputs of the classifier head.
#' @param pretrained load the self-supervised pretrained weights into the
#' feature extractor.
#' @param checkpoint_path path to an upstream pretrained checkpoint
#' (`mtl_5_best.mdl`, `mtl_best.mdl` or `mtl_30_best.mdl`), e.g. from
#' [hn_download_model()], used instead of the copy in the repository when
#' `pretrained = TRUE`.
#' @param weights_path path to a PyTorch `state_dict` file (for example, a
#' fine-tuned model) loaded after the pretrained weights.  Keys starting with
#' `module.` (from `DataParallel`) are renamed.
#' @param repo_dir path to a local copy of the `ssl-wearables` repository.
#' If given, nothing is downloaded (`torch.hub.load(source = "local")`).
#' @param repo,ref GitHub repository and tag/branch/commit to download with
#' `torch.hub`.  See [hn_hub_repo()].
#' @param hub_dir directory for the `torch.hub` cache.  If `NULL`, the
#' `torch.hub` default is used (`~/.cache/torch/hub` or `TORCH_HOME`).
#' @param force_reload re-download the repository even if it is cached.
#' @param device `torch` device, e.g. `"cpu"`, `"cuda:0"` or `"mps"`.  If
#' `NULL`, `cuda:0` or `mps` is used if available, otherwise `cpu`.
#' @param trust_repo passed to `torch.hub.load`.
#' @param verbose print messages from `torch.hub`.
#'
#' @return A Python `torch.nn.Module`
#' @export
#' @examples
#' \donttest{
#' if (harnet_check()) {
#'   model = hn_load_model(epoch_len = 30, device = "cpu")
#' }
#' }
hn_load_model = function(
    epoch_len = 30,
    class_num = 2,
    pretrained = TRUE,
    checkpoint_path = NULL,
    weights_path = NULL,
    repo_dir = NULL,
    repo = hn_hub_repo(),
    ref = hn_hub_ref(),
    hub_dir = NULL,
    force_reload = FALSE,
    device = NULL,
    trust_repo = TRUE,
    verbose = TRUE
) {
  epoch_len = hn_check_epoch_len(epoch_len)
  assertthat::assert_that(
    assertthat::is.count(class_num),
    assertthat::is.flag(pretrained),
    assertthat::is.flag(force_reload),
    assertthat::is.flag(trust_repo),
    assertthat::is.flag(verbose),
    null_or_string(repo_dir),
    null_or_string(hub_dir),
    null_or_string(device),
    null_or_string(ref),
    assertthat::is.string(repo)
  )
  if (!is.null(weights_path)) {
    assertthat::assert_that(assertthat::is.readable(weights_path))
    weights_path = normalizePath(path.expand(weights_path), winslash = "/")
  }
  if (!is.null(checkpoint_path)) {
    assertthat::assert_that(assertthat::is.readable(checkpoint_path))
    checkpoint_path = normalizePath(path.expand(checkpoint_path),
                                    winslash = "/")
    if (!pretrained) {
      warning("checkpoint_path is ignored when pretrained = FALSE")
      checkpoint_path = NULL
    }
  }
  if (!is.null(repo_dir)) {
    assertthat::assert_that(dir.exists(repo_dir))
    repo_dir = normalizePath(path.expand(repo_dir), winslash = "/")
  }
  if (!is.null(hub_dir)) {
    hub_dir = normalizePath(path.expand(hub_dir), winslash = "/",
                            mustWork = FALSE)
  }
  hn = hn_pipeline(convert = FALSE)
  hn$load_model(
    epoch_len = epoch_len,
    class_num = as.integer(class_num),
    pretrained = pretrained,
    repo_dir = repo_dir,
    repo = repo,
    ref = ref,
    weights_path = weights_path,
    checkpoint_path = checkpoint_path,
    device = device,
    force_reload = force_reload,
    hub_dir = hub_dir,
    trust_repo = trust_repo,
    verbose = verbose
  )
}

#' @export
#' @rdname hn_load_model
#' @param model a model from [hn_load_model()]
hn_model_info = function(model) {
  hn = hn_pipeline(convert = FALSE)
  reticulate::py_to_r(hn$model_info(model))
}

#' Download `harnet` Pretrained Weights
#'
#' Downloads only the checkpoint file for one model (17-42 MB) rather than
#' the whole repository, and checks its MD5 sum.
#'
#' @inheritParams hn_load_model
#' @param model_path path to save the checkpoint to.
#' @param ref tag, branch or commit of the `ssl-wearables` repository.
#' @param check_md5 check the MD5 sum of the downloaded file.
#' @param ... additional arguments passed to [curl::curl_download()]
#'
#' @return `hn_download_model` returns the path of the checkpoint;
#' `hn_model_filename` returns the checkpoint's file name in the repository.
#' @export
hn_download_model = function(
    model_path = file.path(tempdir(), hn_model_filename(epoch_len)),
    epoch_len = 30,
    ref = hn_hub_ref(),
    check_md5 = TRUE,
    ...
) {
  epoch_len = hn_check_epoch_len(epoch_len)
  url = paste0(
    "https://github.com/", hn_hub_repo(), "/raw/", ref,
    "/model_check_point/", hn_model_filename(epoch_len)
  )
  tryCatch(
    curl::curl_download(url = url, destfile = model_path, ...),
    error = function(e) {
      stop(
        "Unable to download the harnet model from ", url,
        ". Check your internet connection and try again, or download the ",
        "model manually and supply its path. Details: ", conditionMessage(e),
        call. = FALSE
      )
    }
  )
  if (check_md5) {
    file_md5 = unname(tools::md5sum(model_path))
    if (!identical(file_md5, hn_model_md5(epoch_len))) {
      stop("MD5 sum of ", model_path, " does not match the expected ",
           "harnet", epoch_len, " checkpoint", call. = FALSE)
    }
  }
  model_path
}

#' @export
#' @rdname hn_download_model
hn_model_filename = function(epoch_len = 30) {
  hn_checkpoint(epoch_len)
}
