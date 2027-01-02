sa-gitlab-runner-win
====================

[![CI](https://github.com/softasap/sa-gitlab-runner-win/actions/workflows/ci.yml/badge.svg)](https://github.com/softasap/sa-gitlab-runner-win/actions/workflows/ci.yml)

Installs a GitLab Runner on a Windows host: fetches the upstream
`gitlab-runner-windows-amd64.exe` binary into `C:\GitLab-Runner`, optionally
registers it against your GitLab coordinator and installs + starts the
`gitlab-runner` service, and drops helper PowerShell scripts (`getrunner.ps1`,
`register-custom-cert.ps1`, `register-runner.ps1`). All Windows modules are
used via the `ansible.windows` collection FQCNs (`win_service`, `win_file`,
`win_get_url`, `win_shell`, `win_command`, `win_template`).

Note: Remote windows should be prepared for ansible provisioning in advance. See https://github.com/softasap/sa-win for details.

```pwsh
Set-ExecutionPolicy Bypass -Scope Process -Force;
iex ((New-Object System.Net.WebClient).DownloadString('https://raw.githubusercontent.com/softasap/sa-win/master/bootstrap.ps1'))
```

Requirements
------------

* `ansible.windows` collection on the control node (pinned in
  `molecule/*/requirements.yml`; `ansible-galaxy collection install ansible.windows`)
* WinRM connectivity to the target (`pywinrm` on the control node when
  connecting from Linux — see `box-example/bootstrap.sh`)

Example of usage:

Simple

```YAML

     - {
         role: "sa-gitlab-runner-win"
       }


```

Advanced

```YAML

     - {
         role: "sa-gitlab-runner-win",
         gitlab_runner_ci_url: https://gitlab.com/,
         gitlab_runner_registration_token: SPECIFY,
         gitlab_runner_binary_url: https://gitlab-runner-downloads.s3.amazonaws.com/latest/binaries/gitlab-runner-windows-amd64.exe,
         gitlab_builds_dir: "c:/workspaces/builds",
         gitlab_caches_dir: "c:/workspaces/caches",
         gitlab_shell: powershell, # Select bash or powershell [%RUNNER_SHELL%]
         gitlab_environment: ["GIT_SSL_NO_VERIFY=true"],
         gitlab_runner_description: "{{ ansible_hostname }} - Experimental windows runner"
       }


```

Role variables (defaults in `defaults/main.yml`):

* `option_gitlab_register_runner` — `true` (default) registers the runner and
  installs the service; set to `false` for image/AMI building (binary +
  helper scripts only, register later)
* `gitlab_runner_ci_url` — coordinator URL (default `https://gitlab.com/`)
* `gitlab_runner_registration_token` — token; **`SPECIFY` is a placeholder**,
  automated registration fails until you provide a real one
* `gitlab_runner_binary_url` — runner binary to fetch (default: the
  upstream-tracked S3 `latest` alias of the 19.x line; pin a `/v19.x.y/` URL
  for reproducibility)
* `gitlab_builds_dir`, `gitlab_caches_dir` — work directories
* `gitlab_shell` — `powershell` or `bash` (`[%RUNNER_SHELL%]`)
* `gitlab_tags` — runner tags (not defined by default, falls back to `windows`)
* `gitlab_environment` — list of `NAME=VALUE` env vars passed to the runner as
  repeated `--env` entries (legacy passed the whole list as one broken string)
* `gitlab_runner_description` — runner description

Note, that cmd runner stating from v13 is deprecated.

Token routing (runner 19.x)
---------------------------

Modern GitLab issues runner **authentication tokens** prefixed with `glrt-`.
The role routes them automatically: a `glrt-…` token is passed to
`gitlab-runner.exe register --token`, a legacy registration token keeps the
classic `--registration-token` flag (same routing as the Linux sibling role
`sa-gitlab-runner`). The AMI helper `register-runner.ps1` applies the same
distinction.

Windows runner registration
---------------------------

If you haven't provided `gitlab_runner_registration_token` on install, you will have to proceed with runner registration procedure


To register a Runner under Windows:
Run the following command:

```sh
./gitlab-runner.exe register
```

Enter your GitLab instance URL:

```
Please enter the gitlab-ci coordinator URL (e.g. https://gitlab.com )
https://gitlab.com
```

Enter the token you obtained to register the Runner:

```
Please enter the gitlab-ci token for this runner
xxx
```

Enter a description for the Runner, you can change this later in GitLab’s UI:

```
Please enter the gitlab-ci description for this runner
[hostname] my-runner
```

Enter the tags associated with the Runner, you can change this later in GitLab’s UI:

```
Please enter the gitlab-ci tags for this runner (comma separated):
my-tag,another-tag
```

Enter the Runner executor:

```
Please enter the executor: ssh, docker+machine, docker-ssh+machine, kubernetes, docker, parallels, virtualbox, docker-ssh, shell, powershell, cmd:
cmd
```

If you chose Docker as your executor, you’ll be asked for the default image to be used for projects that do not define one in .gitlab-ci.yml:

```
Please enter the Docker image (eg. ruby:2.6):
alpine:latest
```

Registering runner as service
-----------------------------

Install the Runner as a service and start it. You can either run the service using the Built-in System Account (recommended) or using a user account.

Run service using Built-in System Account (under directory created in step 1. from above, ex.: C:\GitLab-Runner)

```sh
cd C:\GitLab-Runner
.\gitlab-runner.exe install
.\gitlab-runner.exe start
```

Run service using user account (under directory created during install, ex.: C:\GitLab-Runner)

You have to enter a valid password for the current user account, because it’s required to start the service by Windows:
Note, that if this instance is cloud one - do not forget to disable password expiration for that account, or do not forget
to change password in service settings periodically

```sh
cd C:\GitLab-Runner
.\gitlab-runner.exe install --user ENTER-YOUR-USERNAME --password ENTER-YOUR-PASSWORD
.\gitlab-runner.exe start
```

(Optional) Update Runners concurrent value in C:\GitLab-Runner\config.toml to allow multiple concurrent jobs as detailed in advanced configuration details. Additionally, you can use the advanced configuration details to update your shell executor to use Bash or PowerShell rather than Batch.
Voila! Runner is installed, running, and will start again after each system reboot. Logs are stored in Windows Event Log

Side note on a config files, if , saying, you are building some .net stuff

For your user NuGet Config files used:

```
    C:\Users\YOURUSER\AppData\Roaming\NuGet\NuGet.Config
    C:\Program Files (x86)\NuGet\Config\Microsoft.VisualStudio.Offline.config
```

IF  your runner is running on behalf of SYSTEM path will be
```
C:\Windows\system32\config\systemprofile\AppData\Roaming\NuGet\NuGet.Config
```

i.e. home for the system user would be `C:\Windows\system32\config\systemprofile`


Again, if runner is running under system account, you might want to troubleshoot smth interactively, thus you need console
on behalf of system account. What could you do?

Running console as system interactively

```sh
psexec.exe -i -s -d cmd.exe
```

Running console as system in ConEmu

Create launch item `Shells::cmd(System)` with content

```
cmd.exe -new_console:aA
```

You can always check who are you by invoking

```sh
echo %USERDOMAIN%\%USERNAME%
```

or in powershell

```sh
write-host $env:userdomain\$env:username
```

or you might also have similar to linux system whoami utility already

```sh
whoami
```

Using as a part of AMI
----------------------

You are about to install role setting `option_gitlab_register_runner: false`

```YAML

     - {
         role: "sa-gitlab-runner-win",
         gitlab_runner_ci_url: https://gitlab.com/,
         gitlab_runner_registration_token: SPECIFY,
         gitlab_builds_dir: "c:/workspaces/builds",
         gitlab_caches_dir: "c:/workspaces/caches",
         gitlab_shell: powershell,
         gitlab_environment: ["GIT_SSL_NO_VERIFY=true"],
         gitlab_runner_description: "{{ ansible_hostname }} - Experimental windows runner"
       }
```

later, on your ami startup script you can 

```ps1

Set-Location c:\gitlab-runner

Import-Module ./register-runner.ps1

# register default runner with powershell
gitlab-runner-register -gitRegistrationToken SPECIFY  -hostTags "windows"
# OR
# register oldschool runner with windows cmd
gitlab-runner-register -gitRegistrationToken SPECIFY  -hostTags "windows" -gitlab_executor "shell" -gitlab_shell "cmd"

iex "cat .\config.toml | grep token"
if($lastexitcode -ne '0')
{
    while($lastexitcode -ne '0')
    {
        Start-Sleep -s 5
        Write-Host "Retrying registration...."
        # register default runner with powershell
        gitlab-runner-register -gitRegistrationToken SPECIFY  -hostTags "windows"
        # OR
        # register oldschool runner with windows cmd
        gitlab-runner-register -gitRegistrationToken SPECIFY  -hostTags "windows" -gitlab_executor "shell" -gitlab_shell "cmd"
        iex "cat .\config.toml | grep token"
    }
}
Write-Host "Registration complete...."

# install runner service as localsystem
gitlab-service-register

# install runner service on behalf of specific user
Grant-LogonAsService "$env:COMPUTERNAME\ieuser"
gitlab-service-register -gitlab_runner_username "ieuser" -gitlab_runner_pass "Passw0rd!"

```

nearby there is also script for a self signed gitlab runner (`register-custom-cert.ps1`),
as well as version update (`getrunner.ps1` re-downloads the binary referenced
by `gitlab_runner_binary_url`).


box-example
-----------

Standalone consumer play (`box-example/box.yml`, role pulled via galaxy with
`./init_galaxy.sh`) plus an env-driven provisioner. Target a prepared Windows
host over WinRM:

```bash
cd box-example
REMOTE_HOST=<win-ip> BOX_WINRM_PASS='...' ./provision_box.sh
```

(`BOX_WINRM_USER` defaults to `Administrator`; `bootstrap.sh` installs
`ansible` + `pywinrm` on a fresh control node.)

Windows validation limits (important)
-------------------------------------

This role configures **Windows** hosts; the development lab used for this
migration is Linux-only (no Windows-capable libvirt host, no WinRM targets).
Consequences, deliberately documented rather than papered over:

- **What is validated** (locally and in CI): `yamllint`, `ansible-lint`
  (with the `ansible.windows` collection pinned in `requirements.yml`),
  and `molecule syntax` for both scenarios. The default scenario declares the
  real `gusztavvargadr/windows-server` box (WinRM communicator built in) so
  it lights up as soon as Windows infra exists; the docker scenario exists
  for boilerplate/CI wiring only — a syntax pass there is **not** functional
  coverage of the role.
- **What is not validated here**: `molecule create/converge/verify/test`
  (idempotence, verifier asserts). The legacy repo had no molecule and no CI
  at all — the port strictly improves coverage (lint + syntax where before
  there was none), but functional Windows validation remains a standing
  owner TODO (workout-log TODO 1b).
- **Registration is not lab-provable anywhere**: even with a Windows target,
  automated registration needs a live GitLab coordinator + a real token —
  the same documented limit as the Linux sibling `sa-gitlab-runner`.
- **How to run it once Windows infra exists** (a Windows-capable libvirt
  host, or any reachable Windows box):

  ```bash
  poetry install
  make molecule-libvirt        # full default scenario against the Windows box
  # or drive the standalone playbook against your own box:
  cd box-example && REMOTE_HOST=<win-ip> BOX_WINRM_PASS=... ./provision_box.sh
  ```

  The verifier (`molecule/*/verify.yml`) then asserts the Windows OS family,
  the `C:\GitLab-Runner` install dir + binary + a parseable `--version`, the
  three helper scripts and — when a real token + coordinator are wired — the
  running `gitlab-runner` service.

Migration notes (2026-12-30 boilerplate upgrade)
------------------------------------------------

- Scaffolding ported from the current boilerplate (Poetry env, molecule
  default/docker scenarios, GitHub Actions CI + Galaxy release workflow,
  Makefile gates). `tests/Dockerfile.*` Travis harness, `.travis.yml` and the
  prudentia-era `box-example/init.sh`/`.projmodules`/`hosts` (hardcoded
  credentials) are gone — superseded by molecule + `box-example/provision_box.sh`.
- Every `win_*` task now uses the `ansible.windows` FQCN; `with_items`
  became `loop`.
- Latent bug fixed: the legacy register command passed
  `gitlab_environment` (a list) through `"--env '%s'" | format(...)`,
  rendering `--env ['A', 'B']` as a single argument. One `--env` entry per
  list item is emitted now.
- The register task is `no_log: true` (token on the command line).
- Download URL is the default `gitlab_runner_binary_url` var (reused by
  `getrunner.ps1`); legacy hardcode was identical.

Usage with ansible galaxy workflow
----------------------------------

If you installed the `sa-gitlab-runner-win` role using the command


`
   ansible-galaxy install softasap.sa-gitlab-runner-win
`

the role will be available in the folder `library/softasap.sa-gitlab-runner-win`
Please adjust the path accordingly.

```YAML

     - {
         role: "softasap.sa-gitlab-runner-win"
       }

```




Copyright and license
---------------------

Code is dual licensed under the [BSD 3 clause] (https://opensource.org/licenses/BSD-3-Clause) and the [MIT License] (http://opensource.org/licenses/MIT). Choose the one that suits you best.

Reach us:

Subscribe for roles updates at [FB] (https://www.facebook.com/SoftAsap/)

Join gitter discussion channel at [Gitter](https://gitter.im/softasap)

Discover other roles at  http://www.softasap.com/roles/registry_generated.html

visit our blog at http://www.softasap.com/blog/archive.html 
