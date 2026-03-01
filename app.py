"""
Quiz Citologia – Aplicação Flask + MySQL
========================================
Rotas:
  GET/POST /           → Login / Registro
  GET      /dashboard  → Painel do aluno
  GET/POST /quiz       → Jogo
  GET      /resultado  → Tela de resultado
  GET      /logout     → Encerrar sessão
"""

from flask import (
    Flask, render_template, request, redirect,
    url_for, session, flash, g
)
import mysql.connector
from werkzeug.security import generate_password_hash, check_password_hash
import random

# ──────────────────────────────────────────────────────────────
#  Configurações
# ──────────────────────────────────────────────────────────────
app = Flask(__name__)
app.secret_key = "citologia_secret_2024_!@#"  # troque em produção

DB_CONFIG = {
    "host":     "localhost",
    "user":     "root",       # seu usuário MySQL
    "password": "1234",           # sua senha MySQL
    "database": "quiz_citologia",
    "charset":  "utf8mb4",
}

MAX_ERROS       = 10   # erros permitidos por rodada
QUESTOES_RODADA = 20   # questões sorteadas do banco de 50


# ──────────────────────────────────────────────────────────────
#  Banco de dados
# ──────────────────────────────────────────────────────────────
def get_db():
    if "db" not in g:
        g.db = mysql.connector.connect(**DB_CONFIG)
    return g.db


@app.teardown_appcontext
def close_db(_):
    db = g.pop("db", None)
    if db and db.is_connected():
        db.close()


# ──────────────────────────────────────────────────────────────
#  Helpers de sessão
# ──────────────────────────────────────────────────────────────
def logado():
    return "usuario_id" in session


def requer_login():
    if not logado():
        return redirect(url_for("index"))
    return None


# ──────────────────────────────────────────────────────────────
#  ROTA: Login / Registro
# ──────────────────────────────────────────────────────────────
@app.route("/", methods=["GET", "POST"])
def index():
    if logado():
        return redirect(url_for("dashboard"))

    aba = request.args.get("aba", "login")

    if request.method == "POST":
        acao = request.form.get("acao")
        db   = get_db()
        cur  = db.cursor(dictionary=True)

        # ── Registro ──────────────────────────────────────────
        if acao == "registrar":
            nome  = request.form.get("nome", "").strip()
            email = request.form.get("email", "").strip().lower()
            senha = request.form.get("senha", "")
            conf  = request.form.get("confirmar_senha", "")
            aba   = "registro"

            if not all([nome, email, senha, conf]):
                flash("Preencha todos os campos.", "erro")
            elif len(senha) < 6:
                flash("A senha deve ter pelo menos 6 caracteres.", "erro")
            elif senha != conf:
                flash("As senhas não coincidem.", "erro")
            else:
                cur.execute("SELECT id FROM usuarios WHERE email = %s", (email,))
                if cur.fetchone():
                    flash("Este e-mail já está cadastrado.", "erro")
                else:
                    h = generate_password_hash(senha)
                    cur.execute(
                        "INSERT INTO usuarios (nome, email, senha_hash) VALUES (%s, %s, %s)",
                        (nome, email, h)
                    )
                    db.commit()
                    flash("Conta criada com sucesso! Faça login.", "ok")
                    return redirect(url_for("index", aba="login"))

        # ── Login ─────────────────────────────────────────────
        elif acao == "login":
            email = request.form.get("email", "").strip().lower()
            senha = request.form.get("senha", "")

            if not email or not senha:
                flash("Preencha e-mail e senha.", "erro")
            else:
                cur.execute(
                    "SELECT id, nome, senha_hash FROM usuarios WHERE email = %s",
                    (email,)
                )
                u = cur.fetchone()
                if u and check_password_hash(u["senha_hash"], senha):
                    session["usuario_id"]   = u["id"]
                    session["usuario_nome"] = u["nome"]
                    return redirect(url_for("dashboard"))
                else:
                    flash("E-mail ou senha incorretos.", "erro")

    return render_template("index.html", aba=aba)


# ──────────────────────────────────────────────────────────────
#  ROTA: Dashboard
# ──────────────────────────────────────────────────────────────
@app.route("/dashboard")
def dashboard():
    redir = requer_login()
    if redir:
        return redir

    db  = get_db()
    cur = db.cursor(dictionary=True)
    uid = session["usuario_id"]

    # Histórico das últimas 10 sessões
    cur.execute("""
        SELECT id, iniciado_em, finalizado_em,
               total_acertos, total_erros, status
        FROM sessoes_quiz
        WHERE usuario_id = %s
        ORDER BY iniciado_em DESC
        LIMIT 10
    """, (uid,))
    historico = cur.fetchall()

    # Estatísticas gerais
    cur.execute("""
        SELECT
            COUNT(*) AS total_jogos,
            COALESCE(SUM(total_acertos), 0) AS acertos_total,
            COALESCE(SUM(total_erros),   0) AS erros_total,
            COALESCE(SUM(status = 'concluido'), 0) AS aprovacoes
        FROM sessoes_quiz
        WHERE usuario_id = %s AND status != 'em_andamento'
    """, (uid,))
    stats = cur.fetchone()

    # Calcular aproveitamento para cada sessão
    for s in historico:
        total = s["total_acertos"] + s["total_erros"]
        s["perc"] = round((s["total_acertos"] / total) * 100) if total else 0

    return render_template("dashboard.html",
                           historico=historico,
                           stats=stats)


# ──────────────────────────────────────────────────────────────
#  ROTA: Quiz
# ──────────────────────────────────────────────────────────────
@app.route("/quiz", methods=["GET", "POST"])
def quiz():
    redir = requer_login()
    if redir:
        return redir

    db  = get_db()
    cur = db.cursor(dictionary=True)
    uid = session["usuario_id"]

    # ── Iniciar nova sessão ────────────────────────────────────
    if "sessao_id" not in session:
        # Sortear QUESTOES_RODADA ids aleatórios do banco de 50
        cur.execute("SELECT id FROM questoes WHERE ativa = 1")
        todos = [r["id"] for r in cur.fetchall()]
        escolhidos = random.sample(todos, min(QUESTOES_RODADA, len(todos)))

        cur.execute(
            "INSERT INTO sessoes_quiz (usuario_id) VALUES (%s)", (uid,)
        )
        db.commit()
        sid = cur.lastrowid

        session["sessao_id"]    = sid
        session["questoes_ids"] = escolhidos
        session["indice"]       = 0
        session["acertos"]      = 0
        session["erros"]        = 0

    sid    = session["sessao_id"]
    ids    = session["questoes_ids"]
    indice = session["indice"]
    acertos = session["acertos"]
    erros   = session["erros"]
    total   = len(ids)

    # ── Verificar fim de jogo ─────────────────────────────────
    def encerrar(status):
        cur.execute("""
            UPDATE sessoes_quiz
            SET finalizado_em = NOW(), total_acertos = %s,
                total_erros = %s, status = %s
            WHERE id = %s
        """, (session["acertos"], session["erros"], status, sid))
        db.commit()
        ac, er, to = session["acertos"], session["erros"], total
        session.pop("sessao_id", None)
        session.pop("questoes_ids", None)
        session.pop("indice", None)
        session.pop("acertos", None)
        session.pop("erros", None)
        return redirect(url_for("resultado",
                                sid=sid, status=status,
                                acertos=ac, erros=er, total=to))

    if erros >= MAX_ERROS or indice >= total:
        status = "reprovado" if erros >= MAX_ERROS else "concluido"
        return encerrar(status)

    # ── Processar resposta enviada ────────────────────────────
    if request.method == "POST":
        qid      = int(request.form.get("questao_id", 0))
        resposta = request.form.get("resposta", "").upper().strip()

        cur.execute(
            "SELECT resposta_correta FROM questoes WHERE id = %s", (qid,)
        )
        row = cur.fetchone()
        if row:
            correta  = row["resposta_correta"]
            acertou  = resposta == correta
            cur.execute("""
                INSERT INTO respostas (sessao_id, questao_id, resposta_dada, correta)
                VALUES (%s, %s, %s, %s)
            """, (sid, qid, resposta, 1 if acertou else 0))
            db.commit()

            if acertou:
                session["acertos"] += 1
            else:
                session["erros"] += 1
            session["indice"] += 1
            session.modified = True

        # Re-checar encerramento
        if session["erros"] >= MAX_ERROS or session["indice"] >= total:
            status = "reprovado" if session["erros"] >= MAX_ERROS else "concluido"
            return encerrar(status)

        return redirect(url_for("quiz"))

    # ── Carregar questão atual ────────────────────────────────
    qid = ids[session["indice"]]
    cur.execute("SELECT * FROM questoes WHERE id = %s", (qid,))
    questao = cur.fetchone()

    num_atual  = session["indice"] + 1
    progresso  = round((num_atual / total) * 100)
    erros_rest = MAX_ERROS - session["erros"]

    return render_template("quiz.html",
                           questao=questao,
                           num_atual=num_atual,
                           total=total,
                           progresso=progresso,
                           acertos=session["acertos"],
                           erros=session["erros"],
                           erros_rest=erros_rest)


# ──────────────────────────────────────────────────────────────
#  ROTA: Resultado
# ──────────────────────────────────────────────────────────────
@app.route("/resultado")
def resultado():
    redir = requer_login()
    if redir:
        return redir

    sid     = int(request.args.get("sid", 0))
    status  = request.args.get("status", "concluido")
    acertos = int(request.args.get("acertos", 0))
    erros   = int(request.args.get("erros", 0))
    total   = int(request.args.get("total", QUESTOES_RODADA))
    perc    = round((acertos / total) * 100) if total else 0

    db  = get_db()
    cur = db.cursor(dictionary=True)
    cur.execute("""
        SELECT r.resposta_dada, r.correta,
               q.pergunta, q.opcao_a, q.opcao_b, q.opcao_c, q.opcao_d,
               q.resposta_correta
        FROM respostas r
        JOIN questoes q ON q.id = r.questao_id
        WHERE r.sessao_id = %s
        ORDER BY r.id
    """, (sid,))
    revisao = cur.fetchall()

    return render_template("resultado.html",
                           status=status,
                           acertos=acertos,
                           erros=erros,
                           total=total,
                           perc=perc,
                           revisao=revisao)


# ──────────────────────────────────────────────────────────────
#  ROTA: Logout
# ──────────────────────────────────────────────────────────────
@app.route("/logout")
def logout():
    if "sessao_id" in session:
        try:
            db  = get_db()
            cur = db.cursor()
            ac  = session.get("acertos", 0)
            er  = session.get("erros", 0)
            sid = session["sessao_id"]
            cur.execute("""
                UPDATE sessoes_quiz
                SET finalizado_em = NOW(), total_acertos = %s,
                    total_erros = %s, status = 'reprovado'
                WHERE id = %s AND status = 'em_andamento'
            """, (ac, er, sid))
            db.commit()
        except Exception:
            pass
    session.clear()
    return redirect(url_for("index"))


# ──────────────────────────────────────────────────────────────
if __name__ == "__main__":
    app.run(debug=True, host="0.0.0.0", port=5000)
