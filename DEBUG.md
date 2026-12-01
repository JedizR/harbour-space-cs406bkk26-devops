# Debug task

## Hypothesis 1: CGO is enabled

### Reason

if the binary was built with cgo enabled, then it's dynamically linked to the build machine's newer glibc.

### Verification

run the following commands on our machine:
- "file ./main" expected "dynamically linked"
- "ldd ./main" expected "libc.so.6"
- "go version -m ./main | grep CGO" expected "CGO_ENABLED=1"

run the following command on customer machine:
- "ldd --version", expected different version than 2.34

### Fix

run "CGO_ENABLED=0 go build -o main-static main.go"

## Hypothesis 2: The wrong binary was copied

### Reason

The file on the customer VM might not be the ./main we tested, maybe an older build.

### Verification

Run on both our machine and the customer machine, then compare:
- "sha256sum ./main" if the hashes differ, the files aren't the same binary
- "go version -m ./main" compare the Go version and build settings

### Fix

Rebuild from source with a static build.

