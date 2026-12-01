# Security policy

SayCode runs commands and edits files on people's computers, so we take its security seriously and we are grateful to everyone who reports a problem responsibly.

## Reporting a vulnerability

**Please do not open a public issue, discussion or pull request for a security problem.**

Report it privately through GitHub: open the repository's **Security** tab and choose **Report a vulnerability**. Include:

- what the problem is and what an attacker could do with it;
- the exact steps or a minimal proof of concept to reproduce it;
- the SayCode version (`saycode --version`) and your platform;
- whether you believe it is already being exploited.

We acknowledge reports within 3 working days, keep you informed while we work on a fix, and credit you in the release notes if you wish.

## Scope

In scope:

- the code in this repository: the agent, its sandbox and approval behaviour, the installers, the update channel and the SayCode tools;
- anything that lets an untrusted file, web page, repository or prompt make SayCode act beyond what the person allowed.

Out of scope here (report these to the vendor concerned):

- vulnerabilities in the upstream Codex CLI that are not specific to SayCode: report them to OpenAI as described in the [upstream security policy](https://github.com/openai/codex/blob/main/SECURITY.md) (we merge their fixes);
- vulnerabilities in the Saywork service or website: use the same private report form, and say it concerns the service.

## Please do not

- access, change or delete data that is not yours;
- degrade the service for other people (no load or denial-of-service testing);
- publish details before a fix is released and users have had a reasonable time to update.

## Supported versions

Security fixes go into the newest release. Installs made through the VS Code extension update themselves; terminal installs update by running the install command again.
