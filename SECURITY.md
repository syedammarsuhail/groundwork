# Security

Groundwork can create and delete things in your cloud, so security problems matter.

## Report a problem

Open the **Security** tab of this repository and choose **Report a vulnerability**. Only the maintainer sees it. Please don't open a public issue, and never send real keys or passwords.

This is a small project. I try to answer within a week, but I can't promise a time.

## Supported version

Only the newest container image gets fixes.

## What Groundwork does to stay safe

- Agents can't approve, build or delete. A person approves each plan. One exception: a delete timer that a person sets on a development environment.
- It uses short-lived cloud sign-ins where the cloud allows it.
- AI keys that you paste are saved encrypted.
- There is no telemetry. Chat text, settings, plan summaries and log extracts go to the AI company that you choose.

No outside company has tested its security yet.
