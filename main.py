
import os
from urllib.parse import quote_plus, urlparse

import requests
from bs4 import BeautifulSoup
from fastapi import FastAPI, HTTPException, Query
from fastapi.responses import HTMLResponse, JSONResponse

app = FastAPI(title="SkidBrowser", version="0.1.0")

HEADERS = {
    "User-Agent": "Mozilla/5.0 SkidBrowser/0.1"
}

@app.get("/", response_class=HTMLResponse)
async def home():
    return """
    <!DOCTYPE html>
    <html>
    <head>
        <meta name="viewport" content="width=device-width, initial-scale=1">
        <title>SkidBrowser</title>
        <style>
            body {
                background: #101018;
                color: white;
                font-family: Arial;
                text-align: center;
                padding: 40px 15px;
            }
            input {
                width: 85%;
                max-width: 500px;
                padding: 15px;
                border-radius: 14px;
                border: none;
                background: #252535;
                color: white;
            }
            button {
                padding: 14px 22px;
                border: none;
                border-radius: 12px;
                background: #7665ff;
                color: white;
                margin-top: 12px;
            }
        </style>
    </head>
    <body>
        <h1>SkidBrowser</h1>
        <p>Your browser. Your world.</p>
        <form action="/search" method="get">
            <input name="q" placeholder="Search the web..." required>
            <br>
            <button>Search</button>
        </form>
    </body>
    </html>
    """

@app.get("/api/status")
async def status():
    return {
        "name": "SkidBrowser",
        "status": "online",
        "version": "0.1.0"
    }

@app.get("/search")
async def search(q: str = Query(min_length=1, max_length=300)):
    url = "https://html.duckduckgo.com/html/?q=" + quote_plus(q)

    try:
        response = requests.get(
            url, headers=HEADERS, timeout=15
        )
        response.raise_for_status()

        soup = BeautifulSoup(response.text, "html.parser")
        results = []

        for item in soup.select(".result")[:15]:
            link = item.select_one(".result__a")
            snippet = item.select_one(".result__snippet")

            if link:
                results.append({
                    "title": link.get_text(" ", strip=True),
                    "url": link.get("href"),
                    "snippet": snippet.get_text(" ", strip=True)
                    if snippet else ""
                })

        return JSONResponse({
            "query": q,
            "results": results
        })

    except requests.RequestException:
        raise HTTPException(502, "Search service unavailable")

@app.get("/api/fetch")
async def fetch_page(url: str):
    parsed = urlparse(url)

    if parsed.scheme != "https" or not parsed.hostname:
        raise HTTPException(400, "Only HTTPS URLs are allowed")

    if parsed.hostname in ("localhost", "127.0.0.1"):
        raise HTTPException(400, "Invalid destination")

    try:
        response = requests.get(
            url,
            headers=HEADERS,
            timeout=15,
            allow_redirects=False
        )
        response.raise_for_status()

        return {
            "url": url,
            "content_type": response.headers.get("content-type"),
            "html": response.text[:1000000]
        }

    except requests.RequestException:
        raise HTTPException(502, "Unable to fetch website")
