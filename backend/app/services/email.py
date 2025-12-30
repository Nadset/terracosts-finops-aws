import boto3
import os
from botocore.exceptions import ClientError
from email.mime.multipart import MIMEMultipart
from email.mime.text import MIMEText
from email.mime.application import MIMEApplication

# Configuration AWS - Tu peux aussi passer par des variables d'environnement
AWS_REGION = os.getenv("AWS_REGION", "us-east-1")

def get_verified_sender():
    """
    Détecte dynamiquement la première adresse email vérifiée dans ton compte SES.
    Nécessite la permission IAM 'ses:ListIdentities'.
    """
    ses_client = boto3.client('ses', region_name=AWS_REGION)
    try:
        response = ses_client.list_identities(IdentityType='EmailAddress')
        identities = response.get('Identities', [])
        if not identities:
            print("⚠️ Aucune identité vérifiée trouvée dans Amazon SES.")
            return None
        # On retourne la première adresse trouvée
        return identities[0]
    except Exception as e:
        print(f"❌ Erreur lors de la récupération des identités SES : {e}")
        return None

def send_finops_report_email(pdf_content, score, recipient=None):
    """
    Génère et envoie l'email avec le rapport PDF en pièce jointe.
    """
    sender = get_verified_sender()
    
    if not sender:
        return {"status": "error", "message": "No verified sender found"}

    # En mode Sandbox, si aucun destinataire n'est fourni, on s'envoie le mail à soi-même
    target_email = recipient if recipient else sender

    # Création du message MIME
    msg = MIMEMultipart()
    msg['Subject'] = f"📊 Rapport FinOps TerraCosts - Score : {score}/100"
    msg['From'] = sender
    msg['To'] = target_email

    # Corps de l'email (version texte simple)
    body = f"""
    Bonjour,

    Le scan FinOps de votre infrastructure AWS est terminé.
    
    Résultat : {score}/100
    
    Vous trouverez ci-joint le rapport détaillé au format PDF contenant 
    l'analyse du tagging et les opportunités de réduction de coûts.

    Cordialement,
    L'équipe TerraCosts
    """
    msg.attach(MIMEText(body, 'plain'))

    # Ajout de la pièce jointe PDF
    part = MIMEApplication(pdf_content)
    part.add_header('Content-Disposition', 'attachment', filename=f"Rapport_FinOps_{score}.pdf")
    msg.attach(part)

    # Envoi via SES
    ses_client = boto3.client('ses', region_name=AWS_REGION)
    try:
        response = ses_client.send_raw_email(
            Source=sender,
            Destinations=[target_email],
            RawMessage={'Data': msg.as_string()}
        )
        print(f"✅ Email envoyé avec succès ! MessageID: {response['MessageId']}")
        return {"status": "success", "message_id": response['MessageId']}
    
    except ClientError as e:
        error_msg = e.response['Error']['Message']
        print(f"❌ Erreur lors de l'envoi de l'email : {error_msg}")
        return {"status": "error", "message": error_msg}
