# github-as-a-mirror: GitHub Actions CI counted, 2026-11-08 .. 2026-12-08

Measured 2026-12-08 (UTC ~21:00-23:00) by gh 2.106.1 authenticated as the repo owner, read only. Repos: owners grenudi, linux-phone-oco, creation-guidelines pushed since 2026-11-08 (33), plus argenv-opencommons/argenv. Forks grenudi/zed, grenudi/rust-analyzer, grenudi/kmscon: 0 runs. lab-machine, linux, sxmo-utils, lab-agent-results, lens, .github: no workflows.

## Commands
```
gh repo list OWNER --limit 200 --json name,pushedAt -q '.[] | select(.pushedAt >= "2026-11-08") | ...'
gh api repos/O/R/contents/.github/workflows -q '.[].name'
gh api repos/O/R/contents/.github/workflows/W -q .content | base64 -d
gh run list -R O/R --limit 1000 --created '>=2026-11-08' --json databaseId,workflowName,conclusion,status,createdAt,updatedAt,startedAt,event,headBranch,displayTitle,attempt
# repos at the 1000 cap (docs, google-walleye-lab, surya-lab, lab-tools, lab-agent): one call per day, --created YYYY-MM-DD;
# days still at 1000 (docs 2026-11-17: 1602 runs; walleye 2026-11-19: 1253) in 3-hour windows --created 'DTHH:00:00Z..DTHH+2:59:59Z'; merged with jq 'add|unique_by(.databaseId)'
gh run view ID -R O/R --log-failed ; gh api repos/O/R/actions/runs/ID ; gh api repos/O/R/actions/runs/ID/jobs -q .total_count
gh pr list -R O/R --state all --search 'created:>=2026-11-08' --json number,author,headRefName,createdAt,mergedAt,state
curl -s https://www.githubstatus.com/api/v2/incidents.json   # history page itself renders client-side
```

Kind of a workflow: CHECK = tad, ci, CI, check, commitlint, commit-kind, ikb, rust, PR Title, Arch package, Arch pieces, Arch zed (Arch package/pieces also carry a release job on push to main). CRON/BOT = gather, feeds, watch the lab, Upstream watch, Dependabot Updates. PRODUCTION = release/Release (release-please, release-plz, binaries), Packages, Package repository, Assets, pages, pages-build-deployment, Arch release, Release packages, Publish contract API, followers, dist, tad release, conveyor own-commit proof.
Duration = createdAt->updatedAt of the run (includes re-runs and approval waits); start-wait = createdAt->startedAt (run level; job queue time is not in this data).

## 1. Workflows, triggers, secrets (default branch, read 2026-12-08)

| repo/workflow | on | jobs | secrets (names) | timeout-minutes |
|---|---|---|---|---|
| argenv-opencommons_argenv/ci.yml | push,pull_request,workflow_dispatch | test,msrv,conformance,integration | - | 10 |
| argenv-opencommons_argenv/gather.yml | schedule,cron 41 3 * * *,workflow_dispatch | gather | - | - |
| argenv-opencommons_argenv/pr-title.yml | pull_request | check | GITHUB_TOKEN | - |
| argenv-opencommons_argenv/publish-api.yml | push,workflow_dispatch | deploy | - | - |
| argenv-opencommons_argenv/release-plz.yml | push | release-plz | CARGO_REGISTRY_TOKEN,GITHUB_TOKEN | - |
| creation-guidelines_agent-access-oco/gather.yml | schedule,cron 41 3 * * *,workflow_dispatch | gather | - | - |
| creation-guidelines_essence-oco/gather.yml | schedule,cron 41 3 * * *,workflow_dispatch | gather | - | - |
| creation-guidelines_ideal-project-playbook/ci.yml | push,pull_request | verify | - | - |
| creation-guidelines_ideal-project-playbook/commitlint.yml | pull_request | lint | - | - |
| creation-guidelines_ideal-project-playbook/gather.yml | schedule,cron 41 3 * * *,workflow_dispatch | gather | - | - |
| creation-guidelines_ideal-project-playbook/pages.yml | push,workflow_dispatch | deploy | - | - |
| creation-guidelines_ideal-project-playbook/release.yml | push | release-please | - | - |
| creation-guidelines_lab-agent/ci.yml | push,pull_request,workflow_dispatch | test,msrv | - | 15 |
| creation-guidelines_lab-agent/gather.yml | schedule,cron 41 3 * * *,workflow_dispatch | gather | - | - |
| creation-guidelines_lab-agent/release-plz.yml | push,workflow_dispatch | release-plz,deliver | GITHUB_TOKEN | 20 |
| creation-guidelines_lab-agent/repos.yml | workflow_run,workflow_dispatch | tag,publish | REPO_SIGNING_KEY | 20 |
| creation-guidelines_lab-agent/watch-the-lab.yml | workflow_dispatch | watch | LAB_TOKEN,NTFY_INFO_TOPIC,NTFY_SERVER,NTFY_URGENT_TOPIC | 5 |
| creation-guidelines_software-engineering-canon/ci.yml | push,pull_request | verify | - | - |
| creation-guidelines_software-engineering-canon/commitlint.yml | pull_request | lint | - | - |
| creation-guidelines_software-engineering-canon/gather.yml | schedule,cron 41 3 * * *,workflow_dispatch | gather | - | - |
| creation-guidelines_software-engineering-canon/release.yml | push | release-please | - | - |
| creation-guidelines_tad-engine/commitlint.yml | pull_request | lint | - | - |
| creation-guidelines_tad-engine/gather.yml | schedule,cron 41 3 * * *,workflow_dispatch | gather | - | - |
| creation-guidelines_tad-engine/release.yml | push | release-please,binaries | - | 10 |
| creation-guidelines_tad-engine/rust.yml | push,pull_request | test | - | 15 |
| creation-guidelines_text-as-data-template/ci.yml | push,pull_request | verify | - | - |
| creation-guidelines_text-as-data-template/commitlint.yml | pull_request | lint | - | - |
| creation-guidelines_text-as-data-template/release.yml | push | release-please | - | - |
| grenudi_arch-repository/repos.yml | schedule,cron 17 */6 * * *,push,workflow_dispatch | publish | REPO_SIGNING_KEY | - |
| grenudi_ideal-agent/ci.yml | push,pull_request | data,rust,plugin,licences | - | 15 |
| grenudi_ideal-agent/gather.yml | schedule,cron 41 3 * * *,workflow_dispatch | gather | - | - |
| grenudi_ideal-knowledge-base/commitlint.yml | pull_request | lint | - | - |
| grenudi_ideal-knowledge-base/gather.yml | schedule,cron 41 3 * * *,workflow_dispatch | gather | - | - |
| grenudi_ideal-knowledge-base/ikb.yml | push,pull_request | test | - | 15 |
| grenudi_ideal-knowledge-base/release.yml | push,workflow_dispatch | followers,release-please,binaries | - | - |
| grenudi_ideal-knowledge-base/tad.yml | push,pull_request | verify | - | - |
| grenudi_lab-agent-jobs/watch.yml | schedule,cron */15 * * * *,workflow_dispatch | watch | NTFY_INFO_TOPIC,NTFY_SERVER,NTFY_URGENT_TOPIC | 5 |
| grenudi_logik-one/check.yml | push,pull_request | logik,knowledge-base | - | - |
| grenudi_one-research/tad.yml | push,pull_request | verify | - | - |
| grenudi_osctrl-arch/ci.yml | pull_request,workflow_dispatch,workflow_call | package | - | 45 |
| grenudi_osctrl-arch/packages.yml | workflow_run,workflow_dispatch | tag,attach | - | 10 |
| grenudi_osctrl-arch/release.yml | push,workflow_dispatch | release | - | 10 |
| grenudi_osctrl-arch/repos.yml | workflow_run,workflow_dispatch | tag,publish | REPO_SIGNING_KEY | 10 |
| grenudi_osctrl-arch/upstream.yml | schedule,cron 17 6 * * *,workflow_dispatch | bump,prove,propose | - | 5,15 |
| grenudi_rust-ide-one/arch-package.yml | pull_request,push,schedule,cron 0 6 * * 1,workflow_dispatch | package,release,weekly | - | 10,90 |
| grenudi_rust-ide-one/arch-piece-release.yml | workflow_dispatch | attach | - | - |
| grenudi_rust-ide-one/arch-pieces.yml | pull_request,push,workflow_dispatch | package,release | - | 10,45 |
| grenudi_rust-ide-one/tad.yml | push,pull_request | verify | - | - |
| grenudi_rust-lowering-chains-lensed/commitlint.yml | pull_request | lint | - | - |
| grenudi_rust-lowering-chains-lensed/release.yml | push | release-please | - | 10 |
| grenudi_rust-lowering-chains-lensed/rust.yml | push,pull_request | test | - | 15 |
| grenudi_rust-lowering-chains-lensed/tad.yml | push,pull_request | verify | - | - |
| grenudi_schema-from-types/rust.yml | pull_request,push | check | - | - |
| grenudi_snapall/ci.yml | push,pull_request,workflow_dispatch | changes,test,msrv,integration,contract,static-binary,distros,reproducible,completions,nix,licenses,repositories | - | 5,10,15,20 |
| grenudi_snapall/install-snippets.yml | workflow_run,workflow_dispatch | tag,containers,arch,nix | - | 25 |
| grenudi_snapall/pr-title.yml | pull_request | check | GITHUB_TOKEN | 5 |
| grenudi_snapall/release-plz.yml | push,workflow_dispatch | release-plz,binaries,pkgbuild | GITHUB_TOKEN | 20 |
| grenudi_snapall/release-verify.yml | workflow_run,workflow_dispatch | tag,verify,reproduce | GITHUB_TOKEN | 20 |
| grenudi_snapall/repos.yml | workflow_run,workflow_dispatch | tag,arch-build,arch-sign,publish,verify | REPO_SIGNING_KEY | 20 |
| grenudi_snapall/structure.yml | push,workflow_dispatch | metrics | - | 10 |
| linux-phone-oco_device-template/check.yml | pull_request,push | shell,licences,device-toml | - | - |
| linux-phone-oco_device-template/gather.yml | schedule,cron 41 3 * * *,workflow_dispatch | gather | - | - |
| linux-phone-oco_device-template/tad.yml | push,pull_request | verify | - | - |
| linux-phone-oco_docs/ci.yml | push,pull_request | verify | - | - |
| linux-phone-oco_docs/commitlint.yml | pull_request | lint | - | - |
| linux-phone-oco_docs/feeds.yml | schedule,cron 17 4 * * *,workflow_dispatch | feeds | - | - |
| linux-phone-oco_docs/gather.yml | schedule,cron 41 3 * * *,workflow_dispatch | gather | - | - |
| linux-phone-oco_docs/pages.yml | push,schedule,cron 17 */3 * * *,workflow_dispatch | deploy | - | - |
| linux-phone-oco_docs/release.yml | push | release-please | - | - |
| linux-phone-oco_google-walleye-lab/check.yml | pull_request,push | shell,overlay-collisions,modem-firmware,modem-firmware-served,qmicli-qrtr,ufs-off-gate,bootchain-readback,fuel-gauge,image-recipe,cmdline-budget,images-complete,proven-image,dtb-crossover,dtb-rename,dtb-overlay-targets,kernel-config,tas2557-builds,checks-have-sources,licence-coverage,attended-tries,device-toml,install-osfact | - | - |
| linux-phone-oco_google-walleye-lab/gather.yml | schedule,cron 41 3 * * *,workflow_dispatch | gather | - | - |
| linux-phone-oco_google-walleye-lab/tad.yml | push,pull_request | verify | - | - |
| linux-phone-oco_lab-tools/assets.yml | workflow_run,workflow_dispatch | assets,osfact | GITHUB_TOKEN | 45 |
| linux-phone-oco_lab-tools/ci.yml | pull_request,push | rust,osfact-scripts,osfact-deb,osfact-deb-arm64,health-openrc | - | 20,30,45,60 |
| linux-phone-oco_lab-tools/gather.yml | schedule,cron 41 3 * * *,workflow_dispatch | gather | - | - |
| linux-phone-oco_lab-tools/packages.yml | workflow_run,workflow_dispatch | tag,alpine,alpine-neard,alpine-console-scale | APK_SIGNING_KEY | 10 |
| linux-phone-oco_lab-tools/pr-title.yml | pull_request | kind | - | - |
| linux-phone-oco_lab-tools/release-plz.yml | push | release-plz | GITHUB_TOKEN | 20 |
| linux-phone-oco_surya-lab/check.yml | pull_request,push | shell,licences,device-toml | - | - |
| linux-phone-oco_surya-lab/gather.yml | schedule,cron 41 3 * * *,workflow_dispatch | gather | - | - |
| linux-phone-oco_surya-lab/tad.yml | push,pull_request | verify | - | - |
| linux-phone-oco_sxmo-deviceprofiles/check.yml | pull_request,push | profiles | - | - |
| linux-phone-oco_sxmo-deviceprofiles/gather.yml | schedule,cron 41 3 * * *,workflow_dispatch | gather | - | - |

## 2a. Per repo and kind (runs created 2026-11-08..2026-12-08)

| repo | kind | runs | success | failure | cancelled | timed_out | action_required | startup_failure | skipped | not completed | run-hours (created->updated) |
|---|---|---|---|---|---|---|---|---|---|---|---|
| argenv-opencommons/argenv | ALL | 196 | 155 | 12 | 0 | 0 | 29 | 0 | 0 | 0 | 534.4 |
| argenv-opencommons/argenv | CHECK | 129 | 89 | 11 | 0 | 0 | 29 | 0 | 0 | 0 | 533.2 |
| argenv-opencommons/argenv | CRON/BOT | 38 | 37 | 1 | 0 | 0 | 0 | 0 | 0 | 0 | 0.9 |
| argenv-opencommons/argenv | PRODUCTION | 29 | 29 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0.3 |
| creation-guidelines/agent-access-oco | ALL | 26 | 26 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0.8 |
| creation-guidelines/agent-access-oco | CRON/BOT | 26 | 26 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0.8 |
| creation-guidelines/essence-oco | ALL | 28 | 28 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0.9 |
| creation-guidelines/essence-oco | CRON/BOT | 28 | 28 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0.9 |
| creation-guidelines/ideal-project-playbook | ALL | 453 | 301 | 130 | 0 | 0 | 22 | 0 | 0 | 0 | 3 |
| creation-guidelines/ideal-project-playbook | CHECK | 363 | 212 | 129 | 0 | 0 | 22 | 0 | 0 | 0 | 1.7 |
| creation-guidelines/ideal-project-playbook | CRON/BOT | 40 | 40 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 1 |
| creation-guidelines/ideal-project-playbook | PRODUCTION | 50 | 49 | 1 | 0 | 0 | 0 | 0 | 0 | 0 | 0.3 |
| creation-guidelines/lab-agent | ALL | 991 | 780 | 95 | 4 | 0 | 83 | 0 | 29 | 0 | 23.1 |
| creation-guidelines/lab-agent | CHECK | 514 | 370 | 58 | 3 | 0 | 83 | 0 | 0 | 0 | 12.9 |
| creation-guidelines/lab-agent | CRON/BOT | 31 | 31 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 1 |
| creation-guidelines/lab-agent | PRODUCTION | 446 | 379 | 37 | 1 | 0 | 0 | 0 | 29 | 0 | 9.2 |
| creation-guidelines/software-engineering-canon | ALL | 297 | 262 | 3 | 0 | 0 | 32 | 0 | 0 | 0 | 2.3 |
| creation-guidelines/software-engineering-canon | CHECK | 166 | 132 | 2 | 0 | 0 | 32 | 0 | 0 | 0 | 0.5 |
| creation-guidelines/software-engineering-canon | CRON/BOT | 46 | 45 | 1 | 0 | 0 | 0 | 0 | 0 | 0 | 1.1 |
| creation-guidelines/software-engineering-canon | PRODUCTION | 85 | 85 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0.7 |
| creation-guidelines/tad-engine | ALL | 436 | 391 | 23 | 0 | 0 | 22 | 0 | 0 | 0 | 7.6 |
| creation-guidelines/tad-engine | CHECK | 302 | 258 | 22 | 0 | 0 | 22 | 0 | 0 | 0 | 5.6 |
| creation-guidelines/tad-engine | CRON/BOT | 58 | 57 | 1 | 0 | 0 | 0 | 0 | 0 | 0 | 1.2 |
| creation-guidelines/tad-engine | PRODUCTION | 76 | 76 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0.8 |
| creation-guidelines/text-as-data-template | ALL | 14 | 9 | 4 | 1 | 0 | 0 | 0 | 0 | 0 | 0.1 |
| creation-guidelines/text-as-data-template | CHECK | 6 | 4 | 2 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| creation-guidelines/text-as-data-template | CRON/BOT | 4 | 4 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| creation-guidelines/text-as-data-template | PRODUCTION | 4 | 1 | 2 | 1 | 0 | 0 | 0 | 0 | 0 | 0 |
| grenudi/arch-repository | ALL | 8 | 8 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0.3 |
| grenudi/arch-repository | PRODUCTION | 8 | 8 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0.3 |
| grenudi/ideal-agent | ALL | 428 | 424 | 4 | 0 | 0 | 0 | 0 | 0 | 0 | 10.5 |
| grenudi/ideal-agent | CHECK | 407 | 403 | 4 | 0 | 0 | 0 | 0 | 0 | 0 | 9.7 |
| grenudi/ideal-agent | CRON/BOT | 21 | 21 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0.8 |
| grenudi/ideal-knowledge-base | ALL | 952 | 738 | 158 | 0 | 0 | 55 | 0 | 1 | 0 | 10.8 |
| grenudi/ideal-knowledge-base | CHECK | 778 | 569 | 155 | 0 | 0 | 54 | 0 | 0 | 0 | 7.6 |
| grenudi/ideal-knowledge-base | CRON/BOT | 20 | 20 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0.6 |
| grenudi/ideal-knowledge-base | PRODUCTION | 154 | 149 | 3 | 0 | 0 | 1 | 0 | 1 | 0 | 2.6 |
| grenudi/lab-agent-jobs | ALL | 6 | 6 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| grenudi/lab-agent-jobs | CRON/BOT | 6 | 6 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| grenudi/logik-one | ALL | 16 | 16 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0.1 |
| grenudi/logik-one | CHECK | 16 | 16 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0.1 |
| grenudi/one-research | ALL | 142 | 134 | 6 | 0 | 0 | 0 | 1 | 0 | 1 | 0.5 |
| grenudi/one-research | CHECK | 142 | 134 | 6 | 0 | 0 | 0 | 1 | 0 | 1 | 0.5 |
| grenudi/osctrl-arch | ALL | 24 | 23 | 1 | 0 | 0 | 0 | 0 | 0 | 0 | 2.6 |
| grenudi/osctrl-arch | CHECK | 15 | 15 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 2 |
| grenudi/osctrl-arch | CRON/BOT | 2 | 2 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| grenudi/osctrl-arch | PRODUCTION | 7 | 6 | 1 | 0 | 0 | 0 | 0 | 0 | 0 | 0.6 |
| grenudi/rust-ide-one | ALL | 339 | 321 | 18 | 0 | 0 | 0 | 0 | 0 | 0 | 15.3 |
| grenudi/rust-ide-one | CHECK | 330 | 313 | 17 | 0 | 0 | 0 | 0 | 0 | 0 | 15.1 |
| grenudi/rust-ide-one | PRODUCTION | 9 | 8 | 1 | 0 | 0 | 0 | 0 | 0 | 0 | 0.3 |
| grenudi/rust-lowering-chains-lensed | ALL | 51 | 47 | 4 | 0 | 0 | 0 | 0 | 0 | 0 | 0.3 |
| grenudi/rust-lowering-chains-lensed | CHECK | 43 | 39 | 4 | 0 | 0 | 0 | 0 | 0 | 0 | 0.3 |
| grenudi/rust-lowering-chains-lensed | PRODUCTION | 8 | 8 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| grenudi/schema-from-types | ALL | 5 | 4 | 1 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| grenudi/schema-from-types | CHECK | 5 | 4 | 1 | 0 | 0 | 0 | 0 | 0 | 0 | 0 |
| grenudi/snapall | ALL | 26 | 19 | 7 | 0 | 0 | 0 | 0 | 0 | 0 | 0.7 |
| grenudi/snapall | CHECK | 14 | 7 | 7 | 0 | 0 | 0 | 0 | 0 | 0 | 0.5 |
| grenudi/snapall | CRON/BOT | 12 | 12 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0.1 |
| linux-phone-oco/device-template | ALL | 244 | 244 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 1.3 |
| linux-phone-oco/device-template | CHECK | 223 | 223 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0.6 |
| linux-phone-oco/device-template | CRON/BOT | 21 | 21 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0.7 |
| linux-phone-oco/docs | ALL | 7242 | 6587 | 287 | 125 | 0 | 243 | 0 | 0 | 0 | 213.4 |
| linux-phone-oco/docs | CHECK | 4584 | 4246 | 95 | 0 | 0 | 243 | 0 | 0 | 0 | 160.1 |
| linux-phone-oco/docs | CRON/BOT | 75 | 73 | 2 | 0 | 0 | 0 | 0 | 0 | 0 | 1.5 |
| linux-phone-oco/docs | PRODUCTION | 2583 | 2268 | 190 | 125 | 0 | 0 | 0 | 0 | 0 | 51.8 |
| linux-phone-oco/google-walleye-lab | ALL | 7760 | 7644 | 115 | 1 | 0 | 0 | 0 | 0 | 0 | 206 |
| linux-phone-oco/google-walleye-lab | CHECK | 7740 | 7624 | 115 | 1 | 0 | 0 | 0 | 0 | 0 | 205.4 |
| linux-phone-oco/google-walleye-lab | CRON/BOT | 20 | 20 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0.7 |
| linux-phone-oco/lab-tools | ALL | 4554 | 3566 | 883 | 0 | 0 | 103 | 0 | 2 | 0 | 177.6 |
| linux-phone-oco/lab-tools | CHECK | 2566 | 1653 | 810 | 0 | 0 | 103 | 0 | 0 | 0 | 148.8 |
| linux-phone-oco/lab-tools | CRON/BOT | 29 | 29 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0.9 |
| linux-phone-oco/lab-tools | PRODUCTION | 1959 | 1884 | 73 | 0 | 0 | 0 | 0 | 2 | 0 | 27.9 |
| linux-phone-oco/surya-lab | ALL | 1667 | 1662 | 5 | 0 | 0 | 0 | 0 | 0 | 0 | 5.5 |
| linux-phone-oco/surya-lab | CHECK | 1638 | 1633 | 5 | 0 | 0 | 0 | 0 | 0 | 0 | 4.6 |
| linux-phone-oco/surya-lab | CRON/BOT | 29 | 29 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0.9 |
| linux-phone-oco/sxmo-deviceprofiles | ALL | 50 | 50 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 1 |
| linux-phone-oco/sxmo-deviceprofiles | CHECK | 21 | 21 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0.1 |
| linux-phone-oco/sxmo-deviceprofiles | CRON/BOT | 29 | 29 | 0 | 0 | 0 | 0 | 0 | 0 | 0 | 0.9 |
| TOTAL | ALL | 25955 | 23445 | 1756 | 131 | 0 | 589 | 1 | 32 | 1 | |
| TOTAL | CHECK | 20002 | 17965 | 1443 | 4 | 0 | 588 | 1 | 0 | 1 | |
| TOTAL | CRON/BOT | 535 | 530 | 5 | 0 | 0 | 0 | 0 | 0 | 0 | |
| TOTAL | PRODUCTION | 5418 | 4950 | 308 | 127 | 0 | 1 | 0 | 32 | 0 | |

## 2b. Per workflow

| repo | workflow | kind | events | runs | success | failure | cancelled | timed_out | action_required | startup_failure | median min | p90 min | max min | p90 start-wait min | max start-wait min |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| argenv-opencommons/argenv | CI | CHECK | pull_request,push | 75 | 55 | 5 | 0 | 0 | 15 | 0 | 1 | 1.7 | 5.7 | 0 | 0 |
| argenv-opencommons/argenv | Dependabot Updates | CRON/BOT | dynamic | 9 | 9 | 0 | 0 | 0 | 0 | 0 | 0.7 | 0.7 | 0.8 | 0 | 0 |
| argenv-opencommons/argenv | PR Title | CHECK | pull_request | 54 | 34 | 6 | 0 | 0 | 14 | 0 | 0.1 | 0.3 | 31901.1 | 0 | 31900.9 |
| argenv-opencommons/argenv | Publish contract API | PRODUCTION | push | 1 | 1 | 0 | 0 | 0 | 0 | 0 | 0.5 | 0.5 | 0.5 | 0 | 0 |
| argenv-opencommons/argenv | Release | PRODUCTION | push | 28 | 28 | 0 | 0 | 0 | 0 | 0 | 0.6 | 0.8 | 1 | 0 | 0 |
| argenv-opencommons/argenv | gather | CRON/BOT | schedule,workflow_dispatch | 29 | 28 | 1 | 0 | 0 | 0 | 0 | 1.8 | 2.2 | 2.3 | 0 | 0 |
| creation-guidelines/agent-access-oco | gather | CRON/BOT | schedule | 26 | 26 | 0 | 0 | 0 | 0 | 0 | 1.8 | 2.2 | 2.4 | 0 | 0 |
| creation-guidelines/essence-oco | gather | CRON/BOT | schedule,workflow_dispatch | 28 | 28 | 0 | 0 | 0 | 0 | 0 | 1.8 | 2.3 | 2.9 | 0 | 0 |
| creation-guidelines/ideal-project-playbook | Dependabot Updates | CRON/BOT | dynamic | 11 | 11 | 0 | 0 | 0 | 0 | 0 | 0.7 | 0.8 | 0.9 | 0 | 0 |
| creation-guidelines/ideal-project-playbook | ci | CHECK | pull_request,push | 194 | 55 | 128 | 0 | 0 | 11 | 0 | 0.2 | 0.4 | 3.6 | 0 | 0 |
| creation-guidelines/ideal-project-playbook | commitlint | CHECK | pull_request | 169 | 157 | 1 | 0 | 0 | 11 | 0 | 0.3 | 0.3 | 11.3 | 0 | 0 |
| creation-guidelines/ideal-project-playbook | gather | CRON/BOT | schedule,workflow_dispatch | 29 | 29 | 0 | 0 | 0 | 0 | 0 | 1.9 | 2.2 | 2.2 | 0 | 0 |
| creation-guidelines/ideal-project-playbook | pages | PRODUCTION | push | 25 | 24 | 1 | 0 | 0 | 0 | 0 | 0.4 | 0.5 | 0.6 | 0 | 0 |
| creation-guidelines/ideal-project-playbook | release | PRODUCTION | push | 25 | 25 | 0 | 0 | 0 | 0 | 0 | 0.3 | 0.4 | 0.5 | 0 | 0 |
| creation-guidelines/lab-agent | CI | CHECK | pull_request,push | 514 | 370 | 58 | 3 | 0 | 83 | 0 | 0.5 | 0.7 | 504.8 | 0 | 0 |
| creation-guidelines/lab-agent | Package repository | PRODUCTION | workflow_dispatch,workflow_run | 226 | 187 | 10 | 0 | 0 | 0 | 0 | 0.2 | 4.4 | 9.4 | 0 | 7.9 |
| creation-guidelines/lab-agent | Release | PRODUCTION | push,workflow_dispatch | 217 | 191 | 25 | 1 | 0 | 0 | 0 | 0.5 | 1.5 | 53.8 | 0 | 34.5 |
| creation-guidelines/lab-agent | gather | CRON/BOT | schedule,workflow_dispatch | 29 | 29 | 0 | 0 | 0 | 0 | 0 | 2.1 | 2.5 | 2.6 | 0 | 0 |
| creation-guidelines/lab-agent | pages | PRODUCTION | push,workflow_dispatch | 3 | 1 | 2 | 0 | 0 | 0 | 0 | 0.6 | 0.6 | 0.8 | 0 | 0 |
| creation-guidelines/lab-agent | watch the lab | CRON/BOT | schedule,workflow_dispatch | 2 | 2 | 0 | 0 | 0 | 0 | 0 | 0.1 | 0.1 | 0.2 | 0 | 0 |
| creation-guidelines/software-engineering-canon | Dependabot Updates | CRON/BOT | dynamic | 17 | 16 | 1 | 0 | 0 | 0 | 0 | 0.6 | 0.8 | 1 | 0 | 0 |
| creation-guidelines/software-engineering-canon | ci | CHECK | pull_request,push | 104 | 86 | 2 | 0 | 0 | 16 | 0 | 0.2 | 0.2 | 0.4 | 0 | 0 |
| creation-guidelines/software-engineering-canon | commitlint | CHECK | pull_request | 62 | 46 | 0 | 0 | 0 | 16 | 0 | 0.3 | 0.3 | 0.4 | 0 | 0 |
| creation-guidelines/software-engineering-canon | gather | CRON/BOT | schedule,workflow_dispatch | 29 | 29 | 0 | 0 | 0 | 0 | 0 | 1.9 | 2.2 | 4.1 | 0 | 0 |
| creation-guidelines/software-engineering-canon | pages-build-deployment | PRODUCTION | dynamic | 43 | 43 | 0 | 0 | 0 | 0 | 0 | 0.7 | 0.8 | 1.2 | 0 | 0 |
| creation-guidelines/software-engineering-canon | release | PRODUCTION | push | 42 | 42 | 0 | 0 | 0 | 0 | 0 | 0.3 | 0.5 | 0.6 | 0 | 0 |
| creation-guidelines/tad-engine | Dependabot Updates | CRON/BOT | dynamic | 29 | 28 | 1 | 0 | 0 | 0 | 0 | 0.7 | 0.8 | 0.9 | 0 | 0 |
| creation-guidelines/tad-engine | ci | CHECK | pull_request,push | 50 | 42 | 1 | 0 | 0 | 7 | 0 | 0.3 | 0.4 | 48.8 | 0 | 0 |
| creation-guidelines/tad-engine | commitlint | CHECK | pull_request | 104 | 85 | 10 | 0 | 0 | 9 | 0 | 0.3 | 0.4 | 48.8 | 0 | 0.9 |
| creation-guidelines/tad-engine | dist | PRODUCTION | push | 2 | 2 | 0 | 0 | 0 | 0 | 0 | 0.1 | 0.1 | 0.2 | 0 | 0 |
| creation-guidelines/tad-engine | gather | CRON/BOT | schedule,workflow_dispatch | 29 | 29 | 0 | 0 | 0 | 0 | 0 | 1.9 | 2.2 | 2.3 | 0 | 0 |
| creation-guidelines/tad-engine | release | PRODUCTION | push | 73 | 73 | 0 | 0 | 0 | 0 | 0 | 0.3 | 1.4 | 4.8 | 0 | 0 |
| creation-guidelines/tad-engine | rust | CHECK | pull_request,push | 148 | 131 | 11 | 0 | 0 | 6 | 0 | 0.8 | 1.1 | 48.8 | 0 | 0.9 |
| creation-guidelines/tad-engine | tad release | PRODUCTION | push | 1 | 1 | 0 | 0 | 0 | 0 | 0 | 4.6 | 4.6 | 4.6 | 0 | 0 |
| creation-guidelines/text-as-data-template | Dependabot Updates | CRON/BOT | dynamic | 4 | 4 | 0 | 0 | 0 | 0 | 0 | 0.6 | 0.6 | 0.8 | 0 | 0 |
| creation-guidelines/text-as-data-template | ci | CHECK | pull_request,push | 4 | 3 | 1 | 0 | 0 | 0 | 0 | 0.3 | 0.3 | 0.3 | 0 | 0 |
| creation-guidelines/text-as-data-template | commitlint | CHECK | pull_request | 2 | 1 | 1 | 0 | 0 | 0 | 0 | 0.2 | 0.2 | 0.2 | 0 | 0 |
| creation-guidelines/text-as-data-template | pages-build-deployment | PRODUCTION | dynamic | 2 | 0 | 1 | 1 | 0 | 0 | 0 | 0.5 | 0.5 | 0.6 | 0 | 0 |
| creation-guidelines/text-as-data-template | release | PRODUCTION | push | 2 | 1 | 1 | 0 | 0 | 0 | 0 | 0.2 | 0.2 | 0.3 | 0 | 0 |
| grenudi/arch-repository | Package repository | PRODUCTION | push,schedule,workflow_dispatch | 7 | 7 | 0 | 0 | 0 | 0 | 0 | 2.2 | 2.3 | 3.7 | 0 | 0 |
| grenudi/arch-repository | conveyor own-commit proof | PRODUCTION | push | 1 | 1 | 0 | 0 | 0 | 0 | 0 | 0.5 | 0.5 | 0.5 | 0 | 0 |
| grenudi/ideal-agent | ci | CHECK | pull_request,push | 407 | 403 | 4 | 0 | 0 | 0 | 0 | 0.5 | 0.5 | 366.5 | 0 | 365.9 |
| grenudi/ideal-agent | gather | CRON/BOT | schedule,workflow_dispatch | 21 | 21 | 0 | 0 | 0 | 0 | 0 | 2.4 | 2.6 | 2.7 | 0 | 0 |
| grenudi/ideal-knowledge-base | commitlint | CHECK | pull_request | 173 | 105 | 49 | 0 | 0 | 19 | 0 | 0.3 | 0.5 | 15.5 | 0 | 0.5 |
| grenudi/ideal-knowledge-base | followers | PRODUCTION | pull_request | 2 | 0 | 0 | 0 | 0 | 1 | 0 | 0.1 | 0.1 | 0.1 | 0 | 0 |
| grenudi/ideal-knowledge-base | gather | CRON/BOT | schedule | 20 | 20 | 0 | 0 | 0 | 0 | 0 | 2 | 2.3 | 2.4 | 0 | 0 |
| grenudi/ideal-knowledge-base | ikb | CHECK | pull_request,push | 282 | 219 | 47 | 0 | 0 | 16 | 0 | 0.8 | 1.2 | 15.5 | 0 | 0.6 |
| grenudi/ideal-knowledge-base | release | PRODUCTION | push,workflow_dispatch | 152 | 149 | 3 | 0 | 0 | 0 | 0 | 0.6 | 1.7 | 14.3 | 0 | 13.4 |
| grenudi/ideal-knowledge-base | tad | CHECK | pull_request,push | 323 | 245 | 59 | 0 | 0 | 19 | 0 | 0.2 | 0.4 | 15.5 | 0 | 3.6 |
| grenudi/lab-agent-jobs | watch the lab | CRON/BOT | workflow_dispatch | 6 | 6 | 0 | 0 | 0 | 0 | 0 | 0.2 | 0.2 | 0.2 | 0 | 0 |
| grenudi/logik-one | check | CHECK | pull_request,push | 16 | 16 | 0 | 0 | 0 | 0 | 0 | 0.3 | 0.4 | 0.5 | 0 | 0 |
| grenudi/one-research | tad | CHECK | pull_request,push | 142 | 134 | 6 | 0 | 0 | 0 | 1 | 0.2 | 0.3 | 2.5 | 0 | 9.6 |
| grenudi/osctrl-arch | CI | CHECK | pull_request | 15 | 15 | 0 | 0 | 0 | 0 | 0 | 8.1 | 9.3 | 10.2 | 0 | 0 |
| grenudi/osctrl-arch | Package repository | PRODUCTION | workflow_dispatch,workflow_run | 4 | 3 | 1 | 0 | 0 | 0 | 0 | 7.1 | 8.4 | 8.6 | 7.7 | 7.9 |
| grenudi/osctrl-arch | Release | PRODUCTION | push | 2 | 2 | 0 | 0 | 0 | 0 | 0 | 0.2 | 0.2 | 0.3 | 0 | 0 |
| grenudi/osctrl-arch | Release packages | PRODUCTION | workflow_dispatch | 1 | 1 | 0 | 0 | 0 | 0 | 0 | 5.6 | 5.6 | 5.6 | 0 | 0 |
| grenudi/osctrl-arch | Upstream watch | CRON/BOT | schedule | 2 | 2 | 0 | 0 | 0 | 0 | 0 | 0.3 | 0.3 | 0.3 | 0 | 0 |
| grenudi/rust-ide-one | Arch package | CHECK | pull_request,push | 82 | 72 | 10 | 0 | 0 | 0 | 0 | 7.7 | 8 | 22.9 | 0 | 12.1 |
| grenudi/rust-ide-one | Arch pieces | CHECK | pull_request,push | 8 | 8 | 0 | 0 | 0 | 0 | 0 | 2.9 | 3.1 | 3.3 | 0 | 0 |
| grenudi/rust-ide-one | Arch release | PRODUCTION | workflow_dispatch | 9 | 8 | 1 | 0 | 0 | 0 | 0 | 1.9 | 2.4 | 3.2 | 0 | 0 |
| grenudi/rust-ide-one | Arch zed | CHECK | pull_request | 4 | 0 | 4 | 0 | 0 | 0 | 0 | 24.1 | 58.2 | 76.1 | 0 | 0 |
| grenudi/rust-ide-one | tad | CHECK | pull_request,push | 236 | 233 | 3 | 0 | 0 | 0 | 0 | 0.2 | 0.2 | 0.8 | 0 | 0 |
| grenudi/rust-lowering-chains-lensed | commitlint | CHECK | pull_request | 9 | 7 | 2 | 0 | 0 | 0 | 0 | 0.3 | 0.3 | 1.8 | 0 | 0 |
| grenudi/rust-lowering-chains-lensed | release | PRODUCTION | push | 8 | 8 | 0 | 0 | 0 | 0 | 0 | 0.2 | 0.3 | 0.3 | 0 | 0 |
| grenudi/rust-lowering-chains-lensed | rust | CHECK | pull_request,push | 17 | 16 | 1 | 0 | 0 | 0 | 0 | 0.5 | 0.9 | 1.8 | 0 | 0 |
| grenudi/rust-lowering-chains-lensed | tad | CHECK | pull_request,push | 17 | 16 | 1 | 0 | 0 | 0 | 0 | 0.2 | 0.2 | 1.8 | 0 | 0 |
| grenudi/schema-from-types | rust | CHECK | pull_request,push | 5 | 4 | 1 | 0 | 0 | 0 | 0 | 0.3 | 0.3 | 0.3 | 0 | 0 |
| grenudi/snapall | CI | CHECK | pull_request | 7 | 0 | 7 | 0 | 0 | 0 | 0 | 4.9 | 5.1 | 6.7 | 0 | 0 |
| grenudi/snapall | Dependabot Updates | CRON/BOT | dynamic | 12 | 12 | 0 | 0 | 0 | 0 | 0 | 0.6 | 0.8 | 1 | 0 | 0 |
| grenudi/snapall | PR Title | CHECK | pull_request | 7 | 7 | 0 | 0 | 0 | 0 | 0 | 0.1 | 0.1 | 0.2 | 0 | 0 |
| linux-phone-oco/device-template | check | CHECK | pull_request,push | 115 | 115 | 0 | 0 | 0 | 0 | 0 | 0.2 | 0.3 | 0.4 | 0 | 0 |
| linux-phone-oco/device-template | gather | CRON/BOT | schedule | 21 | 21 | 0 | 0 | 0 | 0 | 0 | 1.8 | 2.2 | 2.4 | 0 | 0 |
| linux-phone-oco/device-template | tad | CHECK | pull_request,push | 108 | 108 | 0 | 0 | 0 | 0 | 0 | 0.2 | 0.2 | 0.4 | 0 | 0 |
| linux-phone-oco/docs | Dependabot Updates | CRON/BOT | dynamic | 11 | 11 | 0 | 0 | 0 | 0 | 0 | 0.7 | 0.8 | 0.9 | 0 | 0 |
| linux-phone-oco/docs | ci | CHECK | pull_request,push | 2923 | 2738 | 64 | 0 | 0 | 121 | 0 | 0.7 | 0.9 | 2618.9 | 0 | 56 |
| linux-phone-oco/docs | commitlint | CHECK | pull_request | 1661 | 1508 | 31 | 0 | 0 | 122 | 0 | 0.3 | 0.4 | 2618.9 | 0 | 0 |
| linux-phone-oco/docs | feeds | CRON/BOT | schedule,workflow_dispatch | 35 | 33 | 2 | 0 | 0 | 0 | 0 | 0.8 | 1 | 1.3 | 0 | 0 |
| linux-phone-oco/docs | gather | CRON/BOT | schedule,workflow_dispatch | 29 | 29 | 0 | 0 | 0 | 0 | 0 | 2.1 | 2.3 | 2.6 | 0 | 0 |
| linux-phone-oco/docs | pages | PRODUCTION | push,schedule,workflow_dispatch | 1320 | 1070 | 125 | 125 | 0 | 0 | 0 | 1.1 | 1.4 | 4 | 0 | 0 |
| linux-phone-oco/docs | release | PRODUCTION | push | 1263 | 1198 | 65 | 0 | 0 | 0 | 0 | 0.4 | 0.7 | 1080.6 | 0 | 1079.6 |
| linux-phone-oco/google-walleye-lab | check | CHECK | pull_request,push | 3884 | 3782 | 101 | 1 | 0 | 0 | 0 | 3.2 | 5.1 | 148.6 | 0 | 145 |
| linux-phone-oco/google-walleye-lab | gather | CRON/BOT | schedule | 20 | 20 | 0 | 0 | 0 | 0 | 0 | 2 | 2.4 | 2.5 | 0 | 0 |
| linux-phone-oco/google-walleye-lab | tad | CHECK | pull_request,push | 3856 | 3842 | 14 | 0 | 0 | 0 | 0 | 0.2 | 0.2 | 5 | 0 | 4.7 |
| linux-phone-oco/lab-tools | Assets | PRODUCTION | workflow_run | 495 | 494 | 0 | 0 | 0 | 0 | 0 | 0.2 | 2.1 | 2.4 | 0 | 0 |
| linux-phone-oco/lab-tools | Packages | PRODUCTION | push,workflow_dispatch,workflow_run | 740 | 666 | 73 | 0 | 0 | 0 | 0 | 0.2 | 2 | 7.3 | 0 | 5.8 |
| linux-phone-oco/lab-tools | Release | PRODUCTION | push | 724 | 724 | 0 | 0 | 0 | 0 | 0 | 0.8 | 1.3 | 7.4 | 0 | 6.6 |
| linux-phone-oco/lab-tools | ci | CHECK | pull_request,push | 1697 | 1232 | 402 | 0 | 0 | 63 | 0 | 3.3 | 6.9 | 624 | 0 | 10.4 |
| linux-phone-oco/lab-tools | commit-kind | CHECK | pull_request | 869 | 421 | 408 | 0 | 0 | 40 | 0 | 0.2 | 3 | 624 | 0 | 7.2 |
| linux-phone-oco/lab-tools | gather | CRON/BOT | schedule,workflow_dispatch | 29 | 29 | 0 | 0 | 0 | 0 | 0 | 2 | 2.3 | 2.5 | 0 | 0 |
| linux-phone-oco/surya-lab | check | CHECK | pull_request,push | 934 | 932 | 2 | 0 | 0 | 0 | 0 | 0.2 | 0.2 | 7.3 | 0 | 7 |
| linux-phone-oco/surya-lab | gather | CRON/BOT | schedule,workflow_dispatch | 29 | 29 | 0 | 0 | 0 | 0 | 0 | 1.9 | 2.3 | 2.4 | 0 | 0 |
| linux-phone-oco/surya-lab | tad | CHECK | pull_request,push | 704 | 701 | 3 | 0 | 0 | 0 | 0 | 0.2 | 0.2 | 0.6 | 0 | 0 |
| linux-phone-oco/sxmo-deviceprofiles | check | CHECK | pull_request,push | 21 | 21 | 0 | 0 | 0 | 0 | 0 | 0.2 | 0.2 | 0.2 | 0 | 0 |
| linux-phone-oco/sxmo-deviceprofiles | gather | CRON/BOT | schedule,workflow_dispatch | 29 | 29 | 0 | 0 | 0 | 0 | 0 | 2 | 2.2 | 2.3 | 0 | 0 |

## 3. Stalls

### Runs open or lasting >=45 min (action_required excluded)
| repo | run | workflow | event | branch | created | status/conclusion | created->updated min | created->started min | attempt |
|---|---|---|---|---|---|---|---|---|---|
| argenv-opencommons/argenv | 43900966278 | PR Title | pull_request | release-plz-2026-10-24T09-14-40Z | 2026-11-16T15:51 | completed/success | 31901 | 31900 | 2 |
| creation-guidelines/lab-agent | 43047430567 | Release | push | main | 2026-11-11T15:20 | completed/failure | 53 | 34 | 3 |
| creation-guidelines/lab-agent | 43126458542 | CI | pull_request | release-plz-2026-11-11T21-32-42Z | 2026-11-12T00:19 | completed/failure | 504 | 0 | 1 |
| creation-guidelines/tad-engine | 43063818880 | ci | pull_request | release-please--branches--main | 2026-11-11T17:00 | completed/failure | 48 | 0 | 1 |
| creation-guidelines/tad-engine | 43063818883 | rust | pull_request | release-please--branches--main | 2026-11-11T17:00 | completed/failure | 48 | 0 | 1 |
| creation-guidelines/tad-engine | 43063818987 | commitlint | pull_request | release-please--branches--main | 2026-11-11T17:00 | completed/failure | 48 | 0 | 1 |
| grenudi/ideal-agent | 45140391281 | ci | pull_request | builder/messages-carry-work | 2026-11-23T08:39 | completed/success | 366 | 365 | 2 |
| grenudi/one-research | 47899920401 | tad | pull_request | research/event-based-model | 2026-12-07T19:17 | queued/ | 9 | 9 | 1 |
| grenudi/rust-ide-one | 48167542242 | Arch zed | pull_request | builder/zed-package | 2026-12-08T21:38 | completed/failure | 58 | 0 | 1 |
| grenudi/rust-ide-one | 48151762910 | Arch zed | pull_request | builder/zed-package | 2026-12-08T20:16 | completed/failure | 76 | 0 | 1 |
| linux-phone-oco/docs | 43132350868 | release | push | main | 2026-11-12T01:08 | completed/success | 1080 | 1079 | 2 |
| linux-phone-oco/docs | 43889991849 | commitlint | pull_request | release-please--branches--main | 2026-11-16T14:50 | completed/failure | 530 | 0 | 1 |
| linux-phone-oco/docs | 43889991956 | ci | pull_request | release-please--branches--main | 2026-11-16T14:50 | completed/failure | 530 | 0 | 1 |
| linux-phone-oco/docs | 44080994623 | ci | pull_request | release-please--branches--main | 2026-11-17T12:12 | completed/failure | 53 | 0 | 1 |
| linux-phone-oco/docs | 44080994864 | commitlint | pull_request | release-please--branches--main | 2026-11-17T12:12 | completed/failure | 53 | 0 | 1 |
| linux-phone-oco/docs | 44227467943 | ci | pull_request | release-please--branches--main | 2026-11-18T03:01 | completed/failure | 360 | 0 | 1 |
| linux-phone-oco/docs | 44227468110 | commitlint | pull_request | release-please--branches--main | 2026-11-18T03:01 | completed/failure | 360 | 0 | 1 |
| linux-phone-oco/docs | 44263808071 | ci | pull_request | dependabot/github_actions/actions/upload | 2026-11-18T08:04 | completed/success | 56 | 56 | 2 |
| linux-phone-oco/docs | 44844696249 | commitlint | pull_request | release-please--branches--main | 2026-11-21T00:34 | completed/failure | 2618 | 0 | 1 |
| linux-phone-oco/docs | 44844696360 | ci | pull_request | release-please--branches--main | 2026-11-21T00:34 | completed/failure | 2618 | 0 | 1 |
| linux-phone-oco/docs | 46718107310 | commitlint | pull_request | release-please--branches--main | 2026-12-01T18:43 | completed/failure | 130 | 0 | 1 |
| linux-phone-oco/docs | 46718107348 | ci | pull_request | release-please--branches--main | 2026-12-01T18:43 | completed/failure | 130 | 0 | 1 |
| linux-phone-oco/google-walleye-lab | 44609711249 | check | pull_request | walleye-research-ufs-why-gear1 | 2026-11-19T20:32 | completed/cancelled | 73 | 72 | 2 |
| linux-phone-oco/google-walleye-lab | 45310662327 | check | pull_request | builder/image-recipe-z21 | 2026-11-24T02:12 | completed/success | 72 | 72 | 2 |
| linux-phone-oco/google-walleye-lab | 45574630966 | check | pull_request | builder/nc-job-control | 2026-11-25T08:15 | completed/success | 148 | 144 | 3 |
| linux-phone-oco/google-walleye-lab | 46144370763 | check | pull_request | coordinator/osfact-display-after-try | 2026-11-28T12:22 | completed/success | 126 | 121 | 2 |
| linux-phone-oco/lab-tools | 44187300572 | ci | pull_request | release-plz-2026-11-17T22-09-54Z | 2026-11-17T22:10 | completed/failure | 117 | 0 | 1 |
| linux-phone-oco/lab-tools | 44383615117 | commit-kind | pull_request | release-plz-2026-11-18T19-40-59Z | 2026-11-18T19:45 | completed/failure | 70 | 0 | 1 |
| linux-phone-oco/lab-tools | 44383615152 | ci | pull_request | release-plz-2026-11-18T19-40-59Z | 2026-11-18T19:45 | completed/failure | 70 | 0 | 1 |
| linux-phone-oco/lab-tools | 45354225589 | commit-kind | pull_request | release-plz-2026-11-24T08-13-14Z | 2026-11-24T08:13 | completed/failure | 623 | 0 | 1 |
| linux-phone-oco/lab-tools | 45354225794 | ci | pull_request | release-plz-2026-11-24T08-13-14Z | 2026-11-24T08:13 | completed/failure | 623 | 0 | 1 |
| linux-phone-oco/lab-tools | 45614987621 | ci | pull_request | release-plz-2026-11-25T09-41-38Z | 2026-11-25T12:34 | completed/failure | 71 | 0 | 1 |
| linux-phone-oco/lab-tools | 45614987655 | commit-kind | pull_request | release-plz-2026-11-25T09-41-38Z | 2026-11-25T12:34 | completed/failure | 71 | 0 | 1 |
| linux-phone-oco/lab-tools | 46180574302 | ci | pull_request | release-plz-2026-11-28T19-19-31Z | 2026-11-28T19:19 | completed/failure | 84 | 0 | 1 |
| linux-phone-oco/lab-tools | 46180574312 | commit-kind | pull_request | release-plz-2026-11-28T19-19-31Z | 2026-11-28T19:19 | completed/failure | 84 | 0 | 1 |

grenudi/one-research run 47899920401 (tad, research/event-based-model) created 2026-12-07T19:17Z is still status=queued with 0 jobs at 2026-12-08T22:56Z (27 h). startup_failure 47900888694 at 19:30Z. Both inside GitHub's incident 'Disruption with GitHub Actions' 2026-12-07 19:29-20:09 UTC (critical; Actions, Pages).

### Held for approval / bot-triggered (release PRs opened by github-actions[bot] with GITHUB_TOKEN)
- action_required: 588 runs, all 588 on release-please/release-plz branches (docs 243, lab-tools 103, lab-agent 83, ideal-knowledge-base 55, software-engineering-canon 32, argenv 29, tad-engine 22, ideal-project-playbook 22).
- CHECK runs on release-bot branches: 1501, of which 24 success (re-run by a person), 588 action_required, 889 failure.
- Sampled 23 of the 889 'failure' runs: 21 have 0 jobs, triggering actor github-actions[bot], check suite FAILURE with 0 check runs, no log ('log not found'); 2 had 1 job each and were re-run by grenudi. Cause GitHub gives: not known yet (no annotation).
- Release PRs (gh pr list, created since 2026-11-08): ikb 54 merged, median open->merge <0.1 h, max 95.6 h; lab-agent 56 merged, max 147.3 h; lab-tools 141 merged, max 1.4 h; tad-engine 10 merged; argenv 3 merged; docs 3 merged, 1 open; canon 1 open. Release PRs are merged with their checks never run.
- argenv PR Title run 43900966278: created 2026-11-16T15:51, started after approval 22 days later (31900 min).

### Cron (schedule) delivered vs declared
- gather (cron '41 3 * * *', 15 repos, reusable open-commons-observatory/ocoeco gather.yml): 376 scheduled runs; start after 03:41 UTC median 524 min, p90 642, max 1096.
- docs feeds ('17 4 * * *'): 21 scheduled runs since 2026-11-16; delay median 546 min, max 1096.
- docs pages ('17 */3 * * *', 8/day declared): 51 scheduled runs over 22 days (1-3/day, ~70% of slots not run); delay within slot median 113 min.
- grenudi/arch-repository repos.yml ('17 */6 * * *'): first run 2026-12-07T06:22; 2 scheduled runs (2026-12-08 01:58, 18:22) of 6 slots; the rest push/dispatch. A release elsewhere reaches it only on push, dispatch or this cron.
- osctrl-arch Upstream watch ('17 6 * * *'): ran 2026-12-07 19:52 and 2026-12-08 18:44 (12-13 h late).
- rust-ide-one Arch package weekly ('0 6 * * 1'): 0 scheduled runs seen in window.
- grenudi/lab-agent-jobs watch ('*/15 * * * *'): workflow disabled_manually 2026-11-12; 6 dispatch runs only.

### Killed / timed out
- timed_out: 0 runs in window.
- rust-ide-one Arch zed (PR builder/zed-package, 2026-12-08): 4 runs, 4 failures. 48141181228 (22 min), 48145688794 (24 min): webrtc-sys build script link fails calling x86_64-linux-gnu-gcc (absent in Arch container) - defect. 48151762910 (76 min): rustc for zed bin '(signal: 9, SIGKILL: kill)' with lto=thin, codegen-units=16 - runner memory. 48167542242 (58 min): built, then smoke test refused: 'Running Zed as root or via sudo is unsupported' - defect in the test.

### Runs created during GitHub Actions incidents (githubstatus.com API, component Actions)
| incident start UTC | end | name | runs created | failure | startup_failure/open | cancelled |
|---|---|---|---|---|---|---|
| 2026-12-07T19:29 | 20:09 | Disruption with GitHub Actions | 17 | 2 | 1 | 0 |
| 2026-12-04T01:00 | 02:30 | Incident with Actions | 37 | 6 | 0 | 0 |
| 2026-12-02T16:26 | 20:51 | Incident with Webhooks and Actions | 72 | 9 | 0 | 0 |
| 2026-11-29T03:22 | 03:48 | Incident with Actions | 0 | 0 | 0 | 0 |
| 2026-11-25T15:55 | 16:52 | Investigating degraded experiences across GitHub p | 12 | 0 | 0 | 0 |
| 2026-11-16T11:59 | 16:26 | Incident with Pull Requests | 98 | 2 | 0 | 0 |
| 2026-11-11T20:48 | 21:21 | Impact across multiple GitHub products including A | 0 | 0 | 0 | 0 |
| 2026-11-10T16:10 | 17:55 | Incident with Git Operations and Pull Requests | 55 | 2 | 0 | 0 |
| 2026-11-09T18:12 | 18:59 | Incident with Actions and Checks API | 9 | 2 | 0 | 0 |
| 2026-11-09T10:00 | 11:50 | Incident with Webhooks and Actions | 18 | 1 | 0 | 1 |

No incident on 2026-12-08 UTC in the feed; the nearest is 2026-12-07 19:29-20:09 UTC (20:29-21:09 CET). Status at 2026-12-08T22:56Z: All Systems Operational.

## 4. Failures sampled and classified by their log
| repo | run | workflow (kind) | cause from log | class |
|---|---|---|---|---|
| creation-guidelines/ideal-project-playbook | 44431670212 | ci (CHECK) | no known text file for licence GPL-3.0-or-later / X | defect, reproducible locally |
| creation-guidelines/ideal-project-playbook | 47580490226 | ci (CHECK) | licence X has no text: LICENSE-X (branch build/ideal-knowledge-base-0.33.0 failed 70 times) | defect, repeated pushes |
| grenudi/ideal-knowledge-base | 44106948608 | ikb (CHECK) | clippy: useless use of format! | defect (lint; toolchain on runner may differ) |
| linux-phone-oco/google-walleye-lab | 44546017214 | check (CHECK) | licence-check: patch not covered by REUSE | defect |
| linux-phone-oco/google-walleye-lab | 46126467853 | check (CHECK) | install-osfact: wrong --version message | defect |
| linux-phone-oco/lab-tools | 46663836405 | ci (CHECK) | licence-check: test fixture not covered | defect |
| linux-phone-oco/lab-tools | (last commit-kind failure) | commit-kind (CHECK) | PR title 'builder/manifest grace read' not a conventional kind | defect (policy) |
| grenudi/rust-ide-one | 47772205139 | Arch package (CHECK) | 6 tests in settings_owner failed | defect |
| grenudi/rust-ide-one | 47907015358 | Arch package (CHECK) | test clippy_shows_through_the_bridge failed after 244 s | defect or environment, not known yet |
| grenudi/snapall | 43424957699 | CI (CHECK) | dependabot toolchain 1.100.0: 4 compile errors; repository formats: BadGzipFile while fetching | defect (toolchain bump) + network |
| grenudi/one-research | 47928754311 | tad (CHECK) | composed page stale: run tad canon && tad render && compose-pages | defect (generated file not committed) |
| grenudi/ideal-agent | 44129384480 | ci (CHECK) | docs/index.md hash differs | defect (stale) |
| grenudi/rust-ide-one | 48141181228, 48145688794 | Arch zed (CHECK) | x86_64-linux-gnu-gcc linker absent in Arch container | defect (packaging) |
| grenudi/rust-ide-one | 48151762910 | Arch zed (CHECK) | rustc SIGKILL after 76 min | infrastructure (memory) |
| grenudi/rust-ide-one | 48167542242 | Arch zed (CHECK) | zed refuses to run as root in smoke test | defect (test) |
| grenudi/ideal-knowledge-base, lab-agent, lab-tools, tad-engine, docs | 44070766036, 42550256510, 46557552447, 43063818883, 44844696360 (+16 more by API) | release-PR checks | 0 jobs, bot-triggered, no log | platform guard on bot PRs (not a defect) |
| creation-guidelines/lab-agent | 42551316675 | Release (PROD) | E0463 can't find crate for core (musl targets) | pipeline defect |
| creation-guidelines/lab-agent | 43185427159 | Release (PROD) | release-plz: failed to update packages | not known yet |
| creation-guidelines/lab-agent | 44305981612 | Package repository (PROD) | unit test in oco-agent-github failed | defect |
| linux-phone-oco/docs | 42758634424 | pages (PROD) | No artifacts named github-pages | workflow/concurrency |
| linux-phone-oco/docs | 48143679788 | pages (PROD) | Fetching artifact metadata failed (GitHub suggests checking status) | infrastructure |
| linux-phone-oco/docs | 42658483074 | release (PROD) | GitHub Actions is not permitted to create or approve pull requests | repository setting |
| linux-phone-oco/lab-tools | 47216444646 | Packages (PROD) | Multiple artifacts named github-pages (2) | workflow/concurrency |
