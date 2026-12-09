#!/usr/bin/env bash
# Run only in an approved hosted dispatch; this file is NOT sourced from target.
set -euo pipefail
[[ "${GITHUB_ACTIONS:-}" == true && "${GITHUB_REPOSITORY:-}" == ggettert/zeroclaw ]] || exit 2
[[ "${GITHUB_EVENT_NAME:-}" == workflow_dispatch ]] || exit 2
[[ "${TARGET_SHA:-}" =~ ^[0-9a-fA-F]{40}$ ]] || exit 2
case "${STAGE:-}" in shared|root-cli|runtime|gateway|frontend|schema) ;; *) exit 2;; esac
cd "$GITHUB_WORKSPACE/source"
[[ "$(git rev-parse HEAD)" == "${TARGET_SHA,,}" ]] || exit 2
origin=$(git remote get-url origin)
[[ "$origin" == https://github.com/ggettert/zeroclaw || "$origin" == https://github.com/ggettert/zeroclaw.git ]] || exit 2
export CARGO_BUILD_JOBS=1 CARGO_INCREMENTAL=0 CARGO_PROFILE_DEV_DEBUG=0 CARGO_PROFILE_TEST_DEBUG=0
# Bind every lane to the frozen 33-path merged feature (e80fc744 vs master parent f87236df), not merely a matching SHA shape.
sha256sum --check --strict <<'FROZEN_FEATURE'
89619e2834342a3876cf957ea0f239d781f4ef9a7c18ea362d1632d11079f21e  crates/zeroclaw-gateway/src/api_plugins.rs
6e494ab174a320562d7e1763fd2e661e1c146e6c97e7d00109640fb9f6dfd321  crates/zeroclaw-gateway/src/openapi.rs
5ebe39a21df2864a39acbe14368bc9392495813212e23e8e0899a6a97de84f56  crates/zeroclaw-gateway/tests/plugin_catalog_literal_compat.rs
518cd9e69dbf420204b78c84602f30e77a3ef19812a738d159c9c9288a8d7c29  crates/zeroclaw-i18n/locales/en/cli.ftl
9f261f436f8db6fd4abea2a4b66109176aeed3e63cb4d8b7aff862ca3d3d2953  crates/zeroclaw-i18n/locales/es/cli.ftl
d44214887d1fe9356e876c2bc3be7e051651b65ce2e77d0c3c8657b1ef1ed6bb  crates/zeroclaw-i18n/locales/fr/cli.ftl
72ac3e63a59ff6b738e7594a1dfcdc3454e5dbe7650b818baa803aa83bccc783  crates/zeroclaw-i18n/locales/ja/cli.ftl
6005202486d451129f949a99fae2281ea4065ef2d8cda068627b7dc1258fa86e  crates/zeroclaw-i18n/locales/zh-CN/cli.ftl
cad68edf792c154a867d69b3f7dffab590863f1ea8a3728d370e05bf872589e6  crates/zeroclaw-i18n/src/lib.rs
c2cf4f345afc369ef635fce728ac2249c04c63d13578893c44d94d4c98fa7820  crates/zeroclaw-plugins/examples/registry_argv_fixture.rs
1f435cce9f70c2cc2335936b3d1ea664e779653783558f9ea268862d447a6fbb  crates/zeroclaw-plugins/src/catalog.rs
01c8da75fd4693673688569db417691d3f37ba2308592e0c9e0f8fca743f1166  crates/zeroclaw-plugins/src/registry.rs
15e1a293aaec3283c10fff3dfc077b33d37db77dc4938e98e3254e4fb7934258  crates/zeroclaw-plugins/tests/registry_literal_compat.rs
0b0b1e6e2b4487853bcd4efe406b20fcdc5497e4db5bac84a7de14356733ee2f  crates/zeroclaw-plugins/tests/registry_windows_commands.rs
e6c3917e4e55d1075c5828a82e55b8e5aeb306854a1df8a43d64d15caacf205a  crates/zeroclaw-runtime/src/skills/suggestions.rs
cc7cc4147403644fe48253a380c1d2f9cf6e72d43104834bc9295e314b7edcdc  docs/book/src/plugins/distributing-plugins.md
7c126e0ac179caf26f79857a67fa9ce0f3875cbac05c654ad92b3988a1ea7646  docs/book/src/plugins/index.md
f614e8072eb184897f0f981095be0bb2f118f57dcfd3bc39de3da20ca1afb774  docs/book/src/reference/env-vars.md
4f319a46039d3c4ea410e5dd193ae455c374a7a38e155a7051b7b33903682094  scripts/ci/registry_windows_gate.ps1
9be9adec569d994f1fa9c7b3ae37ed33ae18091944e332b85eb0812fa06c4a71  src/main.rs
d405ff7b16f80b067f94479401601fdf15fb1fd07c615daa96842339582071b5  src/plugin_catalog.rs
16d864ac005993ee6df3a186e186cc433e651ec6b41d7db135aa3b2f622ff948  src/plugin_registry.rs
21afdf205b68ea5ebfcc95d1e4b6c350aee896b88ab345b087f9d74835f520d2  src/plugins/egress_ceremony.rs
77b9c7fa4d1c93b3bac1d918315142d8b0047bdb11c3b1e899fea906e882be7f  src/plugins/update.rs
ddacd2c4199ccbb2dc89ded45fb885f772a08c9db3e50e6ac3c148e02c57d313  src/quickstart_plugins/mod.rs
a41baf96262070e9189f667ba04aa99e15d25cdce9448cc6dc98726f523249cf  src/quickstart_plugins/model.rs
17c7c2bc267405149be7e29e5776ecd65ae302a0a53ab4e445e6b7466744724f  tests/component/mod.rs
8a4bfb08ad11cab33b3d6b709096f22d20e63a08f6d7aa370463c80d3f5198fc  tests/component/plugin_registry_windows_cli.rs
b90a89ae4a1e13c6994112dd1794523d0379647ddf54b35758f55a31a663c87b  tests/component/plugin_update_cli.rs
bddb4cc68d44d719cc2d2e73b2879f736a8da9bf8f1b4d2e663715c3691f0396  web/src/lib/api.ts
2cb2a2a320087ecc2003186e13bc657a4764fdf29d53af8250513160e9f55940  web/src/pages/Plugins.tsx
10ce591d7a4e4dba2d35070626f670418f9401276e6165f2132fdc69d5e4e6d8  web/src/pages/pluginCatalog.test.ts
07640d116504a54c1650d2e8b91086bdac6815b33b18ea21269c495f701c7fff  web/src/pages/pluginCatalog.ts
FROZEN_FEATURE
# No unreviewed extra files relative to cached base (fixture paths are in the allowlist).
expected=$(sed -n '/^sha256sum --check/,/^FROZEN_FEATURE/p' "$GITHUB_WORKSPACE/tooling/scripts/ci/fork_12109_validation.sh" | sed '1d;$d' | cut -c67- | sort)
actual=$(git diff-tree --no-commit-id --name-only -r f87236dfb5e3ecddf78b1ff196a04e4885716185 HEAD | sort)
[[ "$actual" == "$expected" ]] || { echo 'Unexpected target change set'; exit 2; }
# Isolated job scratch, no restored Cargo HOME config or checkout caches.
export CARGO_HOME="$RUNNER_TEMP/12109-cargo" CARGO_TARGET_DIR="$RUNNER_TEMP/12109-target"
mkdir -p "$CARGO_HOME" "$CARGO_TARGET_DIR"
run() { printf '+ '; printf '%q ' "$@"; printf '\n'; "$@"; }
if [[ "$STAGE" != frontend ]]; then
  run cargo --version
  run rustc --version
  # Use stock GNU linker; fail rather than assuming Blacksmith clang/mold setup.
  run cc --version
  run pkg-config --version
fi
# Build one selected test target before listing/running its filtered tests.
# Each selector must discover >=1 non-ignored harness test; fail on empty or ignored.
tests() {
  local selector listing
  local -a args=()
  while [[ "$1" != -- ]]; do args+=("$1"); shift; done
  shift
  run cargo test --locked "${args[@]}" --no-run
  for selector in "$@"; do
    listing=$(run cargo test --locked "${args[@]}" -- "$selector" --list)
    printf '%s\n' "$listing"
    grep -Eq ': test$' <<< "$listing" || { echo "EMPTY selector: $selector"; exit 4; }
    # A focused phase may not silently pass with zero execution / ignored tests.
    run cargo test --locked "${args[@]}" -- "$selector" --test-threads=1 |
      tee "$RUNNER_TEMP/12109-logs/last-test.log"
    grep -Eq 'test result: ok\. [1-9][0-9]* passed; 0 failed; 0 ignored;' "$RUNNER_TEMP/12109-logs/last-test.log" || exit 4
  done
}
case "$STAGE" in
  shared)
    # Small first lane: no WASM backend. Production registry/catalog do not require it.
    tests -p zeroclaw-plugins --no-default-features --lib -- \
      origin_collection_preserves_empty_sources_exact_sets_and_legacy_reader_guard \
      mixed_case_legacy_cache_and_public_command_helpers_remain_compatible \
      cache_refresh_never_widens_an_existing_private_cache \
      raw_registry_arguments_render_for_each_supported_shell \
      new_origin_labels_are_nonempty_private_and_distinguishable \
      catalog::tests::
    tests -p zeroclaw-plugins --no-default-features --test registry_literal_compat -- baseline_registry_literals_remain_source_compatible
    ;;
  root-cli)
    # Real backend + agent runtime are required for Quickstart, without default channel bundle.
    tests -p zeroclaw --no-default-features --features agent-runtime,plugins-wasm-cranelift,channel-filesystem --bin zeroclaw -- \
      registry_selection_preserves_legacy_and_explicit_override_precedence \
      combined_search_retains_actual_origins_and_pinned_install_is_still_ambiguous \
      a_failed_union_keeps_the_previous_cache_and_never_fetches_archives \
      explicit_registry_download_selects_only_the_requested_publisher \
      a_stalled_second_index_keeps_cache_and_requests_no_archive \
      oversized_index_is_rejected_before_json_or_archive_processing \
      mixed_case_http_source_passes_real_preflight_fetch_and_keeps_exact_origin \
      invalid_second_source_is_rejected_before_any_http \
      registry_update_rejects_cross_origin_names_even_with_a_unique_pinned_version \
      selected_origin_load_failure_retry_keeps_raw_origin_and_version \
      successful_choice_labels_do_not_disclose_credentials_or_collapse_publishers \
      multiple_origins_remain_visible_and_create_downloads_only_the_selected_origin \
      selecting_two_publishers_of_one_name_is_refused_before_create
    tests -p zeroclaw --no-default-features --features agent-runtime,plugins-wasm-cranelift,channel-filesystem --test component -- \
      multi_registry_update_requires_explicit_origin_after_original_publisher_removes_package \
      approval_from_environment_selected_origin_pins_that_origin_in_the_real_cli_command \
      successful_union_search_shows_distinct_private_origin_labels_not_credentials
    ;;
  runtime)
    tests -p zeroclaw-runtime --no-default-features --features plugins-wasm-cranelift --lib -- \
      skills::suggestions::tests::union_cache_suggestions_pin_public_origins_and_withhold_private_commands
    ;;
  gateway)
    tests -p zeroclaw-gateway --no-default-features --features schema-export,plugins-wasm,zeroclaw-plugins/plugins-wasm-cranelift --lib -- api_plugins::tests:: publisher_identity_is_distinct_without_exposing_source_urls
    tests -p zeroclaw-gateway --no-default-features --features schema-export,plugins-wasm,zeroclaw-plugins/plugins-wasm-cranelift --test plugin_catalog_literal_compat -- baseline_gateway_literals_remain_source_compatible
    ;;
  frontend)
    run node --version
    # No npm test lifecycle (it also runs unrelated pretest suites). Type-only imports erased.
    run node --experimental-strip-types --test-reporter=tap --test web/src/pages/pluginCatalog.test.ts |
      tee "$RUNNER_TEMP/12109-logs/frontend-test.log"
    grep -Eq '^# pass [1-9][0-9]*$' "$RUNNER_TEMP/12109-logs/frontend-test.log" || exit 4
    ;;
  schema)
    run node --version
    run npm --version
    # Frozen npm lock; no speculative package installation via npx.
    (cd web && run npm ci --no-audit --no-fund)
    # Same canonical exporter as cargo web gen-api; avoid alias's release profile.
    # xtask has broad owning dependencies, but this selects ONE binary, never workspace build.
    run cargo run --locked -p xtask --bin web -- gen-api
    # Assert additive DTOs actually reached the regenerated contract.
    for schema in OriginAvailablePluginPackage OriginPluginCatalogEntry OriginPluginsResponse; do
      grep -Fq "$schema" target/openapi.json || exit 5
      grep -Fq "$schema" web/src/lib/api-generated.ts || exit 5
    done
    (cd web && run npm run typecheck)
    ;;
esac
run git rev-parse HEAD
run df -h "$RUNNER_TEMP"
run free -h
