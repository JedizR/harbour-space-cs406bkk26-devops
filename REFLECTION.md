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
