# 🔬 Quiz Citologia — Python / Flask

Sistema de quiz interativo sobre Citologia com login, banco MySQL,
controle de acertos/erros e questões aleatórias a cada rodada.

---

## 📋 Requisitos

- **Python** 3.8+
- **MySQL** 5.7+ (ou MariaDB 10.3+)
- pip

---

## 🚀 Instalação em 4 passos

### 1. Criar e ativar ambiente virtual

```bash
python -m venv venv

# Linux / macOS
source venv/bin/activate

# Windows
venv\Scripts\activate
```

### 2. Instalar dependências

```bash
pip install -r requirements.txt
```

### 3. Criar o banco de dados

```bash
mysql -u root -p < schema.sql
```

Ou abra o **phpMyAdmin** e importe o arquivo `schema.sql`.

### 4. Configurar a conexão no `app.py`

Abra `app.py` e ajuste o dicionário `DB_CONFIG`:

```python
DB_CONFIG = {
    "host":     "localhost",
    "user":     "root",       # seu usuário MySQL
    "password": "SUA_SENHA",  # sua senha MySQL
    "database": "quiz_citologia",
}
```

### 5. Iniciar o servidor

```bash
python app.py
```

Acesse: **http://localhost:5000**

---

## 📁 Estrutura do Projeto

```
quiz-citologia-python/
├── app.py                   ← Aplicação Flask (rotas + lógica)
├── requirements.txt         ← Dependências Python
├── schema.sql               ← Banco de dados + 50 questões
├── README.md                ← Este arquivo
└── templates/
    ├── base.html            ← Layout base (CSS global + nav)
    ├── index.html           ← Login / Registro
    ← dashboard.html        ← Painel do aluno
    ├── quiz.html            ← Interface do quiz
    └── resultado.html       ← Tela de resultado + revisão
```

---

## 🎮 Funcionalidades

| Recurso | Detalhe |
|---|---|
| **Login / Registro** | Autenticação com senha hash (bcrypt via Werkzeug) |
| **50 Questões** | Banco completo sobre Citologia |
| **Questões Aleatórias** | 20 sorteadas a cada nova rodada |
| **Controle de Erros** | Máximo de 10 erros; quiz encerra automaticamente |
| **Histórico** | Todas as rodadas salvas com acertos, erros e status |
| **Revisão** | Ao finalizar, veja cada questão com a resposta certa |
| **Design Bio-Tech** | Interface escura inspirada em microscopia celular |

---

## ⚙️ Personalizar Regras

No topo de `app.py`:

```python
MAX_ERROS       = 10   # máximo de erros por rodada
QUESTOES_RODADA = 20   # quantas questões por rodada (do banco de 50)
```

---

## 🗄️ Tabelas do Banco

| Tabela | Conteúdo |
|---|---|
| `usuarios` | Nome, e-mail, senha hash |
| `questoes` | As 50 perguntas com 4 opções e resposta correta |
| `sessoes_quiz` | Cada rodada com totais de acertos/erros e status |
| `respostas` | Cada resposta individual por sessão |

---

## 🔒 Segurança

- Senhas com `werkzeug.security.generate_password_hash` (PBKDF2-SHA256)
- Queries com parâmetros `%s` (proteção contra SQL injection)
- Verificação de sessão em todas as páginas protegidas
- `app.secret_key` — troque por uma string aleatória longa em produção

---

## 🌐 Deploy em Produção

Use **Gunicorn** + **Nginx**:

```bash
pip install gunicorn
gunicorn -w 4 -b 0.0.0.0:5000 app:app
```
# quiz_citologia
# quiz_citologia
# quiz_citologia
# quiz_citologia
