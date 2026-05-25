# Installing `glab` and configuring auth

The `mr-review` skill assumes `glab` is installed and authenticated. Use this guide to set it up.

## Install (Linux amd64, Debian/Ubuntu)

```sh
cd /tmp && curl -sLO https://gitlab.com/gitlab-org/cli/-/releases/v1.99.0/downloads/glab_1.99.0_linux_amd64.deb && dpkg -i glab_1.99.0_linux_amd64.deb && glab --version
```

For other platforms see https://gitlab.com/gitlab-org/cli/-/releases.

## Configure auth

`glab` reads config from `~/.config/glab-cli/config.yml`. After install, edit that file so it looks like the template below. Replace `<token>` with a personal access token (scopes: `api`, `read_repository`) and `<user>` with your GitLab username.

To create the token: GitLab → User Settings → Access Tokens → scopes `api`, `read_repository`.

```yaml
# What protocol to use when performing Git operations. Supported values: ssh, https.
git_protocol: ssh
# What editor glab should run when creating issues, merge requests, etc.
editor:
# What browser glab should run when opening links.
browser:
# Markdown renderer style. Available options: [dark, light, notty].
glamour_style: dark
# Allow glab to automatically check for updates.
check_update: true
# Display hyperlinks in terminal output.
display_hyperlinks: true
# Default GitLab hostname to use when no repo context is available.
host: gitlabproxy.lightinfosys.com
# Set to true (1) to disable prompts, or false (0) to enable them.
no_prompt: false
# Send usage data to your GitLab instance.
telemetry: true
# Configuration specific for GitLab instances.
hosts:
    gitlabproxy.lightinfosys.com:
        token: glpat-<token>
        container_registry_domains: gitlabproxy.lightinfosys.com,gitlabproxy.lightinfosys.com:443
        api_host: gitlabproxy.lightinfosys.com
        git_protocol: ssh
        api_protocol: https
        user: <user>
```

## Verify

```sh
glab auth status
```

Should report `Logged in` for `gitlabproxy.lightinfosys.com`.

## Notes

- You might have to change the permission of config.yml `chmod 600 ~/.config/glab-cli/config.yml`
- `glab mr list` (and similar commands) infer the host from the current git repo's remote, so inside a repo cloned from `gitlabproxy.lightinfosys.com` they work without any flag.
- For ad-hoc commands outside a repo, glab falls back to the top-level `host:` setting above.
- To add gitlab.com later, append another entry under `hosts:` — multiple hosts coexist fine.
