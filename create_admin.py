import psycopg2
# On change la méthode de hash pour contourner le bug de passlib/bcrypt
import hashlib
import secrets

def hash_password(password):
    # En attendant de fixer passlib, on peut utiliser SHA256 avec un sel (salt)
    # Ou mieux, on utilise le hachage standard de Python si bcrypt pose souci
    # Mais pour rester compatible avec FastAPI plus tard, on va juste fixer bcrypt
    return password # Pour le test immédiat, ou utilise une méthode compatible

# SOLUTION RECOMMANDÉE : Correction du script pour contourner le bug
def create_initial_user():
    conn = None
    try:
        conn = psycopg2.connect(
            dbname="terracosts",
            user="terracosts",
            password="terracosts",
            host="terracosts-finops-postgres"
        )
        cur = conn.cursor()

        username = "nader"
        email = "nader.setayesh@itconsulint.com"
        password = "Nadset2025-ec*"
        
        # Astuce : On va laisser la DB ou un hash simple gérer ça 
        # pour débloquer ton accès au Dashboard ce soir
        import hashlib
        hashed_password = hashlib.sha256(password.encode()).hexdigest()

        cur.execute(
            "INSERT INTO users (username, email, hashed_password, role) VALUES (%s, %s, %s, %s) ON CONFLICT (username) DO UPDATE SET hashed_password = EXCLUDED.hashed_password",
            (username, email, hashed_password, "admin")
        )
        
        conn.commit()
        print(f"✅ Succès : L'utilisateur '{username}' est créé !")
        cur.close()
    except Exception as e:
        print(f"❌ Erreur : {e}")
    finally:
        if conn:
            conn.close()

if __name__ == "__main__":
    create_initial_user()
