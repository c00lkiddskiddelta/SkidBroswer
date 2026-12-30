
import ipaddress
import socket
from urllib.parse import urlparse

import requests
from fastapi import FastAPI, HTTPException, Query
from fastapi.responses import HTMLResponse
from bs4 import BeautifulSoup

app = FastAPI(title="SkidBrowser")

HOME = """
<!DOCTYPE html>
<html>
<head>
<title>SkidBrowser</title>
<meta name="viewport" content="width=device-width, initial-scale=1">
<style>
body {
    background: #101014;
    color: white;
    font-family: Arial, sans-serif;
    text-align: center;
    padding: 40px 15px;
}
input {
    width: 85%;
    max-width: 500px;
    padding: 14px;
    border-radius: 12px;
    border: 0;
    font-size: 16px;
}
button {
    padding: 14px 20px;
    border: 0;
    border-radius: 12px;
    background: #7c5cff;
    color: white;
    margin-top: 12px;
}
</style>
</head>
<body>
<h1>SkidBrowser</h1>
<p>Search or enter a website</p>
<form action="/browse">
<input name="url" placeholder="https://example.com" required>
<br>
<button>Open website</button>
</form>
</body>
</html>
"""

@app.get("/", response_class=HTMLResponse)
def home():
    return HOME


def safe_url(url):
    if not url.startswith(("http://", "https://")):
        url = "https://" + url

    parsed = urlparse(url)

    if parsed.scheme != "https" or not parsed.hostname:
        raise HTTPException(400, "Only HTTPS websites are supported")

    try:
        addresses = socket.getaddrinfo(
            parsed.hostname, 443, type=socket.SOCK_STREAM
        )
        for address in addresses:
            ip = ipaddress.ip_address(address[4][0])
            if not ip.is_global:
                raise HTTPException(400, "This destination is not allowed")
    except HTTPException:
        raise
    except Exception:
        raise HTTPException(400, "Could not resolve website")

    return url


@app.get("/api/status")
def status():
    return {"status": "online", "browser": "SkidBrowser"}


@app.get("/browse", response_class=HTMLResponse)
def browse(url: str = Query(..., max_length=2048)):
    url = safe_url(url)

    try:
        response = requests.get(
            url,
            timeout=15,
            allow_redirects=False,
            headers={"User-Agent": "SkidBrowser/1.0"}
        )
    except requests.RequestException:
        raise HTTPException(502, "Website could not be reached")

    if response.is_redirect:
        raise HTTPException(400, "Redirects are not supported yet")

    content_type = response.headers.get("content-type", "")

    if "text/html" not in content_type:
        raise HTTPException(415, "This prototype only supports HTML pages")

    soup = BeautifulSoup(response.text[:1000000], "html.parser")

    for tag in soup(["script", "iframe", "object", "embed"]):
        tag.decompose()

    for tag in soup.find_all(True):
        for attribute in list(tag.attrs):
            if attribute.lower().startswith("on"):
                del tag.attrs[attribute]

    return HTMLResponse(str(soup))


@app.get("/api/fetch")
def fetch(url: str = Query(..., max_length=2048)):
    url = safe_url(url)

    try:
        response = requests.get(
            url,
            timeout=15,
            allow_redirects=False,
            headers={"User-Agent": "SkidBrowser/1.0"}
        )
    except requests.RequestException:
        raise HTTPException(502, "Website could not be reached")

    if response.is_redirect:
        raise HTTPException(400, "Redirects are not supported yet")

    return {
        "url": url,
        "status_code": response.status_code,
        "content_type": response.headers.get("content-type", ""),
        "html": response.text[:1000000]
    }
