def get_translations(lang: str = "fr"):
    translations = {
        "fr": {
            "report_title": "Rapport d'Audit FinOps AWS",
            "score_label": "Score Global d'Efficacité",
            "status_label": "Statut de l'Infrastructure",
            "tagging_analysis": "Analyse du Tagging",
            "waste_analysis": "Détection du Gaspillage",
            "inventory_label": "Inventaire des Ressources",
            "no_issues": "Aucune anomalie détectée.",
            "recommendation_title": "Recommandations d'Optimisation",
            "priority_high": "Priorité Haute",
            "priority_low": "Priorité Basse"
        },
        "en": {
            "report_title": "AWS FinOps Audit Report",
            "score_label": "Global Efficiency Score",
            "status_label": "Infrastructure Status",
            "tagging_analysis": "Tagging Analysis",
            "waste_analysis": "Waste Detection",
            "inventory_label": "Resource Inventory",
            "no_issues": "No issues detected.",
            "recommendation_title": "Optimization Recommendations",
            "priority_high": "High Priority",
            "priority_low": "Low Priority"
        }
    }
    return translations.get(lang, translations["fr"])
