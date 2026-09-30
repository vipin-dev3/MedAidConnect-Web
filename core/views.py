from django.http import HttpResponse, JsonResponse

def api_root_view(request):
    """
    Root endpoint handler for the backend service.
    Returns an interactive HTML status dashboard for browser visits,
    or JSON status for API clients.
    """
    if "text/html" in request.META.get("HTTP_ACCEPT", ""):
        html = """<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>MedAidConnect | API Server</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Poppins:wght@600;700;800&family=Inter:wght@400;500;600&display=swap" rel="stylesheet">
    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; }
        body {
            font-family: 'Inter', -apple-system, BlinkMacSystemFont, sans-serif;
            background: #0A0D12;
            color: #E6EDF3;
            min-height: 100vh;
            display: flex;
            align-items: center;
            justify-content: center;
            padding: 24px;
        }
        .card {
            background: #12171F;
            border: 1px solid rgba(212, 175, 55, 0.25);
            border-radius: 28px;
            max-width: 620px;
            width: 100%;
            padding: 44px 36px;
            box-shadow: 0 25px 60px -15px rgba(0, 0, 0, 0.8), 0 0 50px -10px rgba(212, 175, 55, 0.12);
            text-align: center;
        }
        .badge {
            display: inline-flex;
            align-items: center;
            gap: 8px;
            background: rgba(35, 134, 54, 0.18);
            color: #3FB950;
            border: 1px solid rgba(63, 185, 80, 0.35);
            padding: 7px 16px;
            border-radius: 9999px;
            font-size: 13px;
            font-weight: 600;
            margin-bottom: 24px;
        }
        .status-dot {
            width: 8px;
            height: 8px;
            background: #3FB950;
            border-radius: 50%;
            box-shadow: 0 0 10px #3FB950;
            animation: pulse 2s infinite ease-in-out;
        }
        @keyframes pulse {
            0%, 100% { opacity: 1; transform: scale(1); }
            50% { opacity: 0.4; transform: scale(1.3); }
        }
        h1 {
            font-family: 'Poppins', sans-serif;
            font-size: 32px;
            font-weight: 800;
            background: linear-gradient(135deg, #F9F3D8 0%, #D4AF37 50%, #9B750A 100%);
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
            margin-bottom: 12px;
            letter-spacing: -0.5px;
        }
        p {
            color: #8B949E;
            font-size: 14px;
            line-height: 1.6;
            margin-bottom: 32px;
        }
        .links {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 14px;
            margin-bottom: 28px;
        }
        @media (max-width: 480px) {
            .links { grid-template-columns: 1fr; }
        }
        .btn {
            display: flex;
            align-items: center;
            justify-content: center;
            gap: 8px;
            padding: 14px 20px;
            border-radius: 14px;
            text-decoration: none;
            font-weight: 600;
            font-size: 14px;
            transition: all 0.2s ease;
        }
        .btn-primary {
            background: linear-gradient(135deg, #D4AF37 0%, #AA8010 100%);
            color: #0D1117;
            box-shadow: 0 4px 16px rgba(212, 175, 55, 0.35);
        }
        .btn-primary:hover {
            transform: translateY(-2px);
            box-shadow: 0 6px 22px rgba(212, 175, 55, 0.5);
        }
        .btn-secondary {
            background: #1C222C;
            color: #C9D1D9;
            border: 1px solid #2B3340;
        }
        .btn-secondary:hover {
            background: #252D3A;
            color: #FFFFFF;
            transform: translateY(-2px);
        }
        .footer-note {
            font-size: 12px;
            color: #6E7681;
            border-top: 1px solid rgba(255, 255, 255, 0.06);
            padding-top: 20px;
            line-height: 1.5;
        }
        .footer-note strong {
            color: #D4AF37;
        }
    </style>
</head>
<body>
    <div class="card">
        <div class="badge">
            <span class="status-dot"></span>
            Backend API Online & Operational
        </div>
        <h1>MedAidConnect API</h1>
        <p>
            Zero-misuse emergency healthcare crowdfunding platform backend with blockchain verification, automated role-based access control, and hospital escrow disbursements.
        </p>
        <div class="links">
            <a href="/api/docs/" class="btn btn-primary">
                📚 Swagger API Docs
            </a>
            <a href="/admin/" class="btn btn-secondary">
                🔒 Django Admin
            </a>
        </div>
        <div class="footer-note">
            ℹ️ <strong>Looking for the Web Platform?</strong> Open your frontend deployment on Vercel to access the Public Portal and Role Dashboards.
        </div>
    </div>
</body>
</html>"""
        return HttpResponse(html, content_type="text/html")

    return JsonResponse({
        "status": "online",
        "service": "MedAidConnect Backend REST API",
        "version": "1.0.0",
        "endpoints": {
            "swagger_docs": "/api/docs/",
            "schema": "/api/schema/",
            "admin": "/admin/",
            "api_root": "/api/"
        }
    })
