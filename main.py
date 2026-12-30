
import asyncio
import ipaddress
import socket
from urllib.parse import urlparse

from fastapi import FastAPI, HTTPException, Query
from fastapi.responses import HTMLResponse, Response
from playwright.async_api import async_playwright, TimeoutError as PlaywrightTimeout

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
<p>Chromium-powered browser</p>
<form action="/browse">
<input name="url" placeholder="https://example.com" required>
<br>
<button>Open website</button>
</form>
</body>
</html>
"""


def validate_url(url):
    parsed = urlparse(url)

    if parsed.scheme != "https" or not parsed.hostname:
        raise ValueError("Only HTTPS websites are supported")

    if parsed.username or parsed.password:
        raise ValueError("Credentials in URLs are not allowed")

    try:
        port = parsed.port or 443
        addresses = socket.getaddrinfo(
            parsed.hostname, port, type=socket.SOCK_STREAM
        )

        for address in addresses:
            ip = ipaddress.ip_address(address[4][0])
            if not ip.is_global:
                raise ValueError("Private destinations are blocked")

    except ValueError:
        raise
    except Exception:
        raise ValueError("Could not resolve website")

    return url


def normalize_url(url):
    if not url.startswith(("http://", "https://")):
        url = "https://" + url

    return validate_url(url)


async def render_page(url, take_screenshot=False):
    try:
        async with async_playwright() as p:
            browser = await p.chromium.launch(
                headless=True,
                args=["--no-sandbox", "--disable-dev-shm-usage"]
            )

            context = await browser.new_context(
                viewport={"width": 1280, "height": 900},
                device_scale_factor=1,
                ignore_https_errors=False
            )

            # Check every HTTP request, including redirects and resources.
            async def protect_request(route):
                try:
                    validate_url(route.request.url)
                    await route.continue_()
                except Exception:
                    await route.abort()

            await context.route("**/*", protect_request)

            page = await context.new_page()

            response = await page.goto(
                url,
                wait_until="domcontentloaded",
                timeout=25000
            )

            # Give JavaScript and images time to load.
            try:
                await page.wait_for_load_state(
                    "networkidle", timeout=8000
                )
            except PlaywrightTimeout:
                pass

            await page.wait_for_timeout(1200)

            final_url = page.url
            validate_url(final_url)

            html = await page.content()

            screenshot = None
            if take_screenshot:
                screenshot = await page.screenshot(
                    type="png",
                    full_page=True,
                    animations="disabled",
                    timeout=20000
                )

            result = {
                "url": final_url,
                "status_code": response.status if response else 200,
                "content_type": "text/html",
                "html": html,
                "screenshot": screenshot
            }

            await browser.close()
            return result

    except HTTPException:
        raise
    except Exception as error:
        raise HTTPException(
            status_code=502,
            detail=f"Browser could not load website: {str(error)[:250]}"
        )


@app.get("/", response_class=HTMLResponse)
def home():
    return HOME


@app.get("/api/status")
def status():
    return {
        "status": "online",
        "browser": "SkidBrowser",
        "engine": "Chromium"
    }


@app.get("/api/fetch")
async def fetch(url: str = Query(..., max_length=2048)):
    try:
        url = normalize_url(url)
    except ValueError as error:
        raise HTTPException(400, str(error))

    result = await render_page(url)

    return {
        "url": result["url"],
        "status_code": result["status_code"],
        "content_type": result["content_type"],
        "html": result["html"]
    }


@app.get("/api/screenshot")
async def screenshot(url: str = Query(..., max_length=2048)):
    try:
        url = normalize_url(url)
    except ValueError as error:
        raise HTTPException(400, str(error))

    result = await render_page(url, take_screenshot=True)

    return Response(
        content=result["screenshot"],
        media_type="image/png",
        headers={
            "X-Page-URL": result["url"],
            "X-Page-Status": str(result["status_code"])
        }
    )


@app.get("/browse", response_class=HTMLResponse)
async def browse(url: str = Query(..., max_length=2048)):
    try:
        url = normalize_url(url)
    except ValueError as error:
        raise HTTPException(400, str(error))

    result = await render_page(url)
    return HTMLResponse(result["html"])
