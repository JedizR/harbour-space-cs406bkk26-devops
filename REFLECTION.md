# Reflection — introduction-to-builds

## What did I do?

- I added Go to my PATH with export PATH=/usr/local/go/bin:$PATH and confirmed go1.27.3 with go version. 
- Inside ~/app I ran go build main.go, which produced a single executable called main next to the source file. 
- Running ./main printed "Server started on port 4444" and held the terminal, and I opened App tab and see {"Name":"Hello","Description":"World","Url":"localhost:4444"}.
- Setting up the repo took longer than I thought. My first git init ran in my home directory, so it staged every dotfile, and GitHub push protection rejected the push because .config/gh/hosts.yml contained my GitHub OAuth token. I deleted that repository, re-initialised inside ~/app, added a .gitignore for the binaries, and pushed only main.go and .gitignore.

## What was most surprising?

The stripped build. go build -ldflags='-s -w' shrank the binary from 9,789,554 bytes to 6,643,975 bytes, about 2/3 of the original, saving roughly 3 MB without changing a line of code.

## What's still unclear?

I don't fully understand why a pure Go program needs libc. go version -m ./main shows CGO_ENABLED=1, and I know the net package can use the system's C resolver for DNS, but I can't yet say which parts of net/http actually call into libc, or what will be lost when building with CGO_ENABLED=0.

---

# Reflection — docker-build-deploy

## What does an orchestrator do with a HEALTHCHECK?

Docker Swarm acts on it: a service task reporting unhealthy gets killed and rescheduled, while plain Docker only records the status and does nothing.

## Why pin the base image by digest?

Pinning prevents golang:1.27.3 being re-pushed upstream and my unchanged Dockerfile silently building on different bytes, at the cost of having to bump the digest by hand when the base gets patched.

---

# Reflection — deploy-to-kubernetes

## What does each probe control that the other doesn't?

Readiness only removes the Pod from the Service's endpoints while it keeps running, whereas liveness kills and restarts the container, so a deadlocked process that still accepts TCP is recovered by liveness alone.

## Why set both requests and limits?

With neither the Pod is BestEffort and is OOM-killed first under node pressure, and with limits but no requests Kubernetes copies the limits into requests, reserving my full ceiling on every node.

---

# Reflection — deployment-to-cloud

## What did the Terraform plan catch that the console would have hidden?

It rejected t2.micro as not free-tier-eligible on my account before anything launched, which the console's instance-type dropdown would have let me pick and fail on later.

## What was more annoying in Terraform than in the console?

The console generates a key pair and hands you the .pem in one click, whereas aws_key_pair only imports a public key, so I had to ssh-keygen first and move the private half into Jenkins myself.

## What does :22 open to the world cost, and what does locking it down cost?

A public sshd draws internet-wide credential-stuffing scans within minutes, so one weak key is enough; narrowing it to my laptop's /32 breaks the Jenkins deploy, which runs from the playground's network.