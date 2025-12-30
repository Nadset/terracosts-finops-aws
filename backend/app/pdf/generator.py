from jinja2 import Environment, FileSystemLoader
from weasyprint import HTML
try:
    from .i18n import get_translations
except ImportError:
    from pdf.i18n import get_translations # Fallback selon la façon dont tu lances l'app
from pathlib import Path

BASE_DIR = Path(__file__).resolve().parent

env = Environment(
    loader=FileSystemLoader(str(BASE_DIR / "templates"))
)

def generate_pdf(report: dict, lang: str = "fr") -> bytes:
    """
    Transforme le dictionnaire 'report' en PDF via Jinja2 et WeasyPrint.
    """
    t = get_translations(lang)

    template = env.get_template("report.html")
    
    # On passe le rapport au template. 
    # Grâce au **report, les clés comme 'score', 'summary' et 'details'
    # deviennent directement accessibles dans le HTML.
    html_content = template.render(
        **report,
        t=t,
        lang=lang
    )

    # Indispensable pour que WeasyPrint trouve ton fichier report.css
    html = HTML(
        string=html_content,
        base_url=str(BASE_DIR)
    )

    return html.write_pdf()
