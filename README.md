# Groundwork

Design a Kubernetes cluster, read the plan, press a button, and Groundwork builds it. On AWS (EKS), Azure (AKS), Google Cloud (GKE) or your own Linux servers (K3s). Then download all the infrastructure code and keep it.

![Groundwork connects a test server, shows the plan, waits for approval, builds a Kubernetes cluster and offers the code to download](images/demo.gif)

*A real run on the free test server. The build part is shown 4 times faster.*

> **Early version.** Small development clusters were built and deleted for real on AWS, Azure and Google Cloud. Production clusters were not. Test it in a separate account first.

This repository holds the steps and the start files. The app itself is a ready-made container image, and its source code is not public.

**Choose one:** [on your computer, free](#try-it-for-free-without-a-cloud) · [on a server in your AWS account](#on-a-server-in-your-aws-account) · [one job, then finished](#run-one-job-start-build-take-the-code-finished) · [keep it running](#keep-it-running)

## What it looks like

**Design it.** The price and the diagram change while you edit.

![The design page with a small AWS cluster of 2 machines for about $170 a month](images/design.png)

**Read the plan, then approve it.** You see every item before anything is built.

![The approval page lists 50 items to create, with the buttons Yes, build it and No, go back](images/plan.png)

**Use it, and take the code with you.**

![The finished cluster with its version, machines, cost and first commands](images/ready.png)

*The last two pictures show the example with sample data that is built into the app.*

## Try it for free, without a cloud

You need [Docker](https://docs.docker.com/get-started/get-docker/) with at least 4 GB of memory. This starts Groundwork and a pretend Linux server on your computer, and builds a real, small Kubernetes cluster on it.

```
git clone https://github.com/syedammarsuhail/groundwork
cd groundwork
docker compose -f compose.try.yaml up -d --wait
docker compose -f compose.try.yaml logs groundwork
```

1. The last command shows a **setup code**. Open http://localhost:8080 and create your account with it.
2. Press **Connect the test server**, then **Review plan**.
3. Read the plan and press **Yes, build it**.

The test server is a privileged container, so use it only on your own computer. To remove everything: `docker compose -f compose.try.yaml down -v`.

On Windows you can double-click `start-container.cmd` instead.

## Run one job: start, build, take the code, finished

Groundwork can work like a machine that exists only for one job:

```
docker run -d --name groundwork -e GROUNDWORK_ONE_JOB=1 -p 127.0.0.1:8080:8080 -v groundwork_data:/data ghcr.io/syedammarsuhail/groundwork
docker logs groundwork
```

1. Open http://localhost:8080 and create your account with the setup code from the log.
2. Connect your cloud, design, and approve the plan. Groundwork needs a cloud sign-in for this: see below.
3. When the build is done, press **Download everything**. Groundwork stops by itself 15 minutes later, or when you press **Stop now**.

**On your own computer with AWS (Windows or Mac):** the command above can't sign in to AWS by itself. If the AWS CLI already works on your computer, start Groundwork with this command instead. It lets Groundwork read your AWS profile, but not change it:

```
docker run -d --name groundwork -e GROUNDWORK_ONE_JOB=1 -p 127.0.0.1:8080:8080 -v "$HOME/.aws:/home/app/.aws:ro" -v groundwork_data:/data ghcr.io/syedammarsuhail/groundwork
```

No AWS CLI, or on Linux? Use [a server in your AWS account](#on-a-server-in-your-aws-account). For Azure, Google Cloud and your own servers, see [Keep it running](#keep-it-running).

What you built keeps running. The code is also saved, so you can copy it after Groundwork has stopped: `docker cp groundwork:/data/finished .`

- **The download holds the OpenTofu state, which can contain secrets.** Keep it private and never put it in Git.
- **To change or delete the cluster later,** use the downloaded code with [OpenTofu](https://opentofu.org), or start Groundwork again with `docker start groundwork`. Use only one of the two.
- If a build fails, Groundwork stays on, so you can read why and try again.

## On a server in your AWS account

You need no Docker, no terminal and no keys. This makes one small server with https. The server costs about $22 a month while it runs. A cluster that you build costs extra, and the app shows an estimate before you approve.

**1. Make the server (about 7 minutes)**

1. Download [groundwork-aws.yaml](https://raw.githubusercontent.com/syedammarsuhail/groundwork/main/groundwork-aws.yaml) (right-click, **Save link as**).
2. Sign in to AWS, choose a region at the top right, and open **CloudFormation**. Press **Create stack**, then **Upload a template file**, and choose the file.
3. Name it `groundwork`. If the server should switch itself off when the build is done, choose **yes** in the first setting. Press **Next**, tick the box about IAM, and create the stack.
4. When it says **CREATE_COMPLETE**, open the **Outputs** tab and then the link **OpenThisFirst**. Create your account there.

**2. Let it build in your account**

1. In Groundwork, open **Cloud accounts** and press **Create role in AWS**. A file downloads, and AWS opens.
2. Upload that file the same way. Name the stack `groundwork-access`, tick the box about IAM, and create it.
3. Back in Groundwork, type a name and your 12-digit AWS account number, and press **Check and connect**.

**3. Build, and take your code**

1. Open **Design**, choose AWS and a name. For the cheapest test, choose **Small** machines and set the fewest and the most to 2 (about $170 a month, or $0.23 an hour). You can skip the AI key. Press **Review plan**.
2. Read the plan and its cost. Press **Yes, build it**. A cluster often takes 10 to 20 minutes.
3. When it is ready, open **Manage** and download your code.

**4. Clean up, so that nothing keeps costing money**

1. **First** delete the cluster in Groundwork: **Manage**, then **Delete this environment**. Approve the deletion plan and wait until it is gone. If the server has switched itself off, start it again in **EC2** first. If the deletion stops with an error, start it once more: it continues where it stopped.
2. Then delete the two stacks in CloudFormation: `groundwork-access` and `groundwork`.
3. A last copy of the data stays as a snapshot in **EC2, Snapshots**. Delete it when you don't need it any more.

A server that is switched off still costs a few dollars a month for its disks and its address, until you delete the stack.

## Keep it running

For a team, or for many environments, leave it on:

```
docker run -d --name groundwork --restart unless-stopped -p 127.0.0.1:8080:8080 -v groundwork_data:/data ghcr.io/syedammarsuhail/groundwork
```

- **Cloud sign-in and SSH keys:** use the files here. `cp .env.example .env`, fill in what you need, and run `docker compose up -d`. The comments in `.env.example` say which file each cloud needs.
- **On a server:** put an HTTPS proxy in front, and set `GROUNDWORK_HOSTS` and `GROUNDWORK_HTTPS=1`.
- **Back up the `groundwork_data` volume.** Without it, Groundwork can't change or delete what it built.
- **Update:** `docker compose pull`, then `docker compose up -d`.
- **Forgot the password?** `docker exec groundwork python -m app login YOUR-USER-ID`

## Free and Pro

| | Free | Pro |
|---|---|---|
| Development clusters on AWS, Azure or Google Cloud | 1 at a time | No limit |
| Live design, prices and cloud comparison | Yes | Yes |
| AI agents, with your own AI key | Yes | Yes |
| You approve every plan | Yes | Yes |
| **Download all your infrastructure code** | Yes | Yes |
| The test server on your computer | Yes | Yes |
| Production clusters | No | Yes |
| Your own Linux servers | No | Yes |
| Docker containers on AWS | No | Yes |
| Teammates with their own sign-in | No | Yes |
| Delete timers, checks for changes, planned upgrades | No | Yes |
| Rules and your own templates | No | Yes |

**Pro is $49 (US) a month for one installation.** Write to sales@nebulens.dev and you get a key. Paste it on the **Plan** page. The key is checked on your machine, and nothing is sent to us. When Pro ends, what you built keeps running, and you can still delete it and download its code.

## How it works

1. **You design** with a form, or in a chat with AI agents that use your own key (Claude, OpenAI, Gemini, Grok or OpenRouter).
2. **Groundwork plans.** It runs OpenTofu and shows every item that will be created, with the cost.
3. **You approve.** The agents can ask for a plan, but they have no way to approve one.
4. **It builds** exactly the plan that you approved.

- **Your cluster lives in your cloud, not in Groundwork.** If Groundwork stops, the cluster keeps running.
- **What leaves your machine:** requests to your cloud, downloads of the build tools, and, if you use the agents, chat text, settings, plan summaries and log extracts to the AI company you chose. Nothing goes to us.
- **Only Claude was tested with a real AI account.** The others were tested with simulated answers.

## Help

Questions and problems: open an issue. Security problems: see [SECURITY.md](SECURITY.md). Terms: [LICENSE](LICENSE).
