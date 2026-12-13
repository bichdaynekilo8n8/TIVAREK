#!/usr/bin/env python3
"""Smoke-test a disposable Tivarek instance with a generated customer account.

Run on the same computer as the disposable server:
    python3 scripts/smoke-db-auth.py http://127.0.0.1:8080 --disposable-db
The test intentionally leaves one synthetic account in that database.
"""
import argparse
import http.cookiejar
from html.parser import HTMLParser
from urllib.error import HTTPError
from urllib.parse import urlencode, urlsplit
from urllib.request import build_opener, HTTPCookieProcessor, HTTPRedirectHandler, ProxyHandler, Request
from uuid import uuid4


class NoRedirect(HTTPRedirectHandler):
    def redirect_request(self, *args):
        return None


class CsrfField(HTMLParser):
    field = None

    def handle_starttag(self, tag, attrs):
        attrs = dict(attrs)
        if tag == "input" and attrs.get("name") == "_csrf":
            self.field = attrs.get("value")


def expect(condition, label):
    if not condition:
        raise SystemExit("FAIL: " + label)
    print("PASS:", label)


def client(base):
    opener = build_opener(ProxyHandler({}), HTTPCookieProcessor(http.cookiejar.CookieJar()), NoRedirect())

    def call(path, data=None):
        headers = {"Content-Type": "application/x-www-form-urlencoded"} if data is not None else {}
        req = Request(base + path, urlencode(data).encode() if data is not None else None, headers)
        try:
            res = opener.open(req, timeout=10)
        except HTTPError as error:
            res = error
        with res:
            return res.status, res.headers.get("Location", ""), res.read().decode("utf-8", "replace")

    return call


def form(call, path, data):
    status, _, html = call(path)
    fields = CsrfField()
    fields.feed(html)
    expect(status == 200 and bool(fields.field), f"form {path}: HTTP {status}, CSRF field present")
    return call(path, {**data, "_csrf": fields.field})


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("base_url")
    parser.add_argument("--disposable-db", action="store_true", required=True)
    base = parser.parse_args().base_url.rstrip("/")
    uri = urlsplit(base)
    if uri.scheme != "http" or uri.hostname not in {"127.0.0.1", "localhost", "::1"} or uri.path or uri.query or uri.fragment:
        parser.error("Only a loopback HTTP server with no URL path is allowed.")
    call = client(base)
    for path in ("/", "/san-pham", "/san-pham?q=phu+kien", "/gio-hang", "/sua-chua", "/tra-cuu-bao-hanh"):
        status, _, html = call(path)
        expect(status == 200 and len(html) > 100, f"public page {path}: HTTP {status}")
    user = "check" + uuid4().hex[:14]
    password = "TestOnly-" + uuid4().hex
    rotated = "Rotated-" + uuid4().hex
    status, location, _ = form(call, "/register", {
        "username": user, "fullName": "Kiểm thử Tivarek", "phone": "099" + str(int(uuid4().hex[:6], 16)).zfill(8)[-7:],
        "email": "", "password": password, "confirmPassword": password,
    })
    expect(status in (302, 303) and urlsplit(location).path == "/login", "registration redirects to login")
    status, location, _ = form(call, "/login", {"username": user, "password": password})
    expect(status in (302, 303) and urlsplit(location).path == "/account", "customer signs into account")
    for path in ("/account", "/account/orders", "/account/repairs", "/account/warranties"):
        status, _, _ = call(path)
        expect(status == 200, f"customer page {path}: HTTP {status}")
    status, _, _ = call("/admin")
    expect(status == 403, "customer does not have admin access")
    other = client(base)
    status, location, _ = form(other, "/login", {"username": user, "password": password})
    expect(status in (302, 303) and urlsplit(location).path == "/account", "second customer session is active")
    status, location, _ = form(call, "/doi-mat-khau", {
        "currentPassword": password, "newPassword": rotated, "confirmPassword": rotated,
    })
    expect(status in (302, 303) and urlsplit(location).path == "/login", "password change requires renewed sign-in")
    status, location, _ = other("/account")
    expect(status in (302, 303) and urlsplit(location).path == "/login", "password rotation revokes the second session")
    call = client(base)
    status, location, _ = form(call, "/login", {"username": user, "password": rotated})
    expect(status in (302, 303) and urlsplit(location).path == "/account", "new password signs into account")


if __name__ == "__main__":
    main()
