# AuthProxy

[AuthProxy](https://authproxy.app) puts Google, GitHub, Microsoft or your own OIDC sign-in in front of any web app, API or MCP server, at Cloudflare's edge, with no change to the backend's code. Apps on your laptop or a private network work too, through AuthProxy Tunnel.

Open-source tools (Apache-2.0):

- **[cli](https://github.com/getauthproxy/cli)**: the `authproxy` command-line client for the control plane.
- **[connector](https://github.com/getauthproxy/connector)**: the AuthProxy Tunnel connector. It serves a local app behind sign-in over one outbound connection, with no public URL and no open port.
- **[homebrew-tap](https://github.com/getauthproxy/homebrew-tap)**: `brew install getauthproxy/tap/authproxy` and `brew install getauthproxy/tap/authproxy-connector`.

Documentation: <https://authproxy.app/docs> · Security: [policy](https://github.com/getauthproxy/.github/blob/main/SECURITY.md)
