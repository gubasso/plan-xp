# Proxy configuration

A plain note. It is neither a decision record nor a reference page, and plan-xp
does not care: it is a path that resolves, which is the whole contract.

The supported path is an HTTP proxy passed on the command line. Provider-specific
authentication is not supported and is not planned.

```console
$ service --proxy http://proxy.internal:8080 health
ok
```
