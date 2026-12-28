<p align="center">
  <img src="assets/repo-logo.svg" alt="github-grammar logo" width="100%">
</p>

# leemgs / github-grammar

> 🚴 A sandbox repository for exercising and evaluating GitHub features —
> CI examples, templates, documentation and a small site-health notification script.

🌐 **Landing page (GitHub Pages):** <https://leemgs.github.io/github-grammar/>

Originally exported from `code.google.com/p/leemgs`, this repository is kept as a
playground for testing GitHub functions (issues, pull requests, labels, releases,
CODEOWNERS, CI services, pages and notifications).

## What is inside

| Path | What it demonstrates |
| --- | --- |
| `.travis/` | 19 historical Travis CI configuration samples (C, C++, Python, Java, PHP, Ruby, Pascal, Bash, Android) and a shared `build.sh` |
| `.jenkins/build.sh` | Jenkins-style build entry point (CMake configure/build, `BUILD_ENVIRONMENT` selects MKL/CUDA/Android) |
| `.azure-pipelines/` | Azure Pipelines sample (`azure-pipelines-gstreamer.yml`) |
| `docker/ubuntu-16.04-cpu-minimal/` | Minimal Ubuntu 16.04 CPU container that builds Caffe2 |
| `Documentation/` | Contributor guides: coding convention, commit messages, codecov/Travis, doxygen, unit testing, archiving large data |
| `.github/` | Issue templates (bug / feature / support), PR template, CODEOWNERS, contributing guide, release notes checklist |
| `script/site-down-notification.sh` | Bash script that checks whether web sites are up and emails a notification when one is down |
| `test/` | Small text fixtures (`test1.txt` – `test4.txt`) used for commit / release practice |
| `Doxyfile`, `.clang-format`, `.clang-tidy`, `.pylintrc`, `.vimrc` | Editor and linter configuration samples |
| `.gitattributes`, `.gitignore` | Line-ending / binary / diff attributes and ignore rules |
| `index.html`, `_config.yml` | GitHub Pages landing page (Jekyll theme `jekyll-theme-slate`) |
| `CODE_OWNERS.txt`, `VERSION_NUMBER` | Maintainer list and the version string (`0.9.0`) |

The CI samples (`.travis/build.sh`, `.jenkins/build.sh`, the Docker file) were taken from a
Caffe2-style project layout: they call `scripts/build_android.sh`, `scripts/build_ios.sh`
and `scripts/get_python_cmake_flags.py`, which are **not** part of this repository, so they
are references rather than runnable builds here.

## Quick start

```bash
git clone https://github.com/leemgs/github-grammar.git
cd github-grammar
```

### Site-down notification script

```bash
# 1) local mail command (default)
bash script/site-down-notification.sh

# 2) Gmail SMTP through sendmail (ssmtp) — password comes from the environment
SMTP_PASSWORD='your-gmail-app-password' USE_SENDMAIL=1 bash script/site-down-notification.sh
```

- Edit the `websites` / `toemail` values at the top of the script before running it. It performs live HTTP checks and can send real email; use the offline checks below when reviewing the repository.
- Optional environment variables: `USE_SENDMAIL` (`1` = Gmail SMTP, `0` = local `mail`),
  `SMTP_PASSWORD` (required when `USE_SENDMAIL=1`), `CURL_TIMEOUT` (seconds, default `10`).
- Exit code is `0` when every site is up and `1` when at least one site is down, so it can
  be wired directly into cron or a CI job.
- ⚠️ The SMTP password is never stored in the repository — only read from the environment.

> 마지막 줄: 이 스크립트는 웹사이트가 응답하지 않을 때 메일로 알려 주며, 비밀번호는 환경변수
> `SMTP_PASSWORD`로만 받습니다.

## Checking the repository

There is no build or unit-test suite. Syntax/format checks that work offline:

```bash
bash -n script/site-down-notification.sh
bash -n .travis/build.sh && bash -n .jenkins/build.sh
# Verify the example Git file attributes without creating any files
git check-attr diff -- example.cs
git check-attr merge -- example.sln example.csproj example.vcxproj
python3 -c "import yaml,sys; [yaml.safe_load(open(f)) for f in sys.argv[1:]]" .travis/.travis-*.yml .azure-pipelines/*.yml
```

## Related

- Landing page: <https://leemgs.github.io/github-grammar/>
- GitHub profile: <https://github.com/leemgs>
- Homepage: <https://leemgs.github.io/>

## License

`COPYING` — WTFPL, Version 2 (see the file for the full text).
