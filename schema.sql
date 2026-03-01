-- ============================================================
--  QUIZ CITOLOGIA (Python/Flask) - Schema MySQL
--  Execute: mysql -u root -p < schema.sql
-- ============================================================

CREATE DATABASE IF NOT EXISTS quiz_citologia CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE quiz_citologia;

CREATE TABLE IF NOT EXISTS usuarios (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    email VARCHAR(150) NOT NULL UNIQUE,
    senha_hash VARCHAR(255) NOT NULL,
    criado_em TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS questoes (
    id INT AUTO_INCREMENT PRIMARY KEY,
    pergunta TEXT NOT NULL,
    opcao_a VARCHAR(350) NOT NULL,
    opcao_b VARCHAR(350) NOT NULL,
    opcao_c VARCHAR(350) NOT NULL,
    opcao_d VARCHAR(350) NOT NULL,
    resposta_correta CHAR(1) NOT NULL,
    ativa TINYINT(1) DEFAULT 1
);

CREATE TABLE IF NOT EXISTS sessoes_quiz (
    id INT AUTO_INCREMENT PRIMARY KEY,
    usuario_id INT NOT NULL,
    iniciado_em TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    finalizado_em TIMESTAMP NULL,
    total_acertos INT DEFAULT 0,
    total_erros INT DEFAULT 0,
    status ENUM('em_andamento','concluido','reprovado') DEFAULT 'em_andamento',
    FOREIGN KEY (usuario_id) REFERENCES usuarios(id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS respostas (
    id INT AUTO_INCREMENT PRIMARY KEY,
    sessao_id INT NOT NULL,
    questao_id INT NOT NULL,
    resposta_dada CHAR(1) NOT NULL,
    correta TINYINT(1) NOT NULL,
    respondido_em TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (sessao_id) REFERENCES sessoes_quiz(id) ON DELETE CASCADE,
    FOREIGN KEY (questao_id) REFERENCES questoes(id)
);

-- ============================================================
--  50 QUESTÕES DE CITOLOGIA
-- ============================================================
INSERT INTO questoes (pergunta, opcao_a, opcao_b, opcao_c, opcao_d, resposta_correta) VALUES
('Qual é a unidade básica e funcional de todos os seres vivos?','Tecido','Órgão','Célula','Organismo','C'),
('Qual organela é responsável pela produção de energia (ATP) nas células eucarióticas?','Ribossomo','Mitocôndria','Núcleo','Complexo de Golgi','B'),
('O que difere uma célula procarionte de uma eucarionte?','A célula procarionte possui mitocôndrias','A célula procarionte não possui núcleo definido','A célula eucarionte não possui membrana plasmática','A célula procarionte possui retículo endoplasmático','B'),
('Qual estrutura controla a entrada e saída de substâncias na célula?','Parede celular','Membrana plasmática','Núcleo','Vacúolo','B'),
('O processo pelo qual a célula engole partículas sólidas é denominado:','Pinocitose','Exocitose','Fagocitose','Osmose','C'),
('Qual organela é responsável pela síntese de proteínas?','Lisossomo','Ribossomo','Centríolo','Vacúolo','B'),
('A membrana plasmática é composta principalmente por:','Proteínas e carboidratos','Lipídios e proteínas','DNA e RNA','Carboidratos e DNA','B'),
('Em qual organela ocorre a fotossíntese nas células vegetais?','Mitocôndria','Núcleo','Cloroplasto','Complexo de Golgi','C'),
('O retículo endoplasmático rugoso recebe esse nome porque:','Possui muitas dobras em sua membrana','Possui ribossomos aderidos à sua superfície','É rugoso ao tato','Produz lipídios rugosos','B'),
('Qual é a função principal do Complexo de Golgi?','Produção de energia','Síntese de DNA','Processamento e secreção de proteínas','Digestão intracelular','C'),
('Os lisossomos são organelas responsáveis por:','Produzir ATP','Realizar a digestão intracelular','Sintetizar lipídios','Armazenar cálcio','B'),
('O nucléolo é uma estrutura localizada no:','Citoplasma','Membrana plasmática','Núcleo','Mitocôndria','C'),
('Qual é a função principal do nucléolo?','Armazenar DNA','Produzir RNA ribossômico','Controlar a divisão celular','Realizar a respiração celular','B'),
('A parede celular, encontrada em células vegetais e fungos, é composta principalmente por:','Proteínas','Lipídios','Celulose (vegetais) ou quitina (fungos)','Amido','C'),
('O que é osmose?','Transporte de proteínas através da membrana','Difusão de água através de membrana semipermeável','Englobamento de partículas pela célula','Síntese de ATP','B'),
('O citoesqueleto é composto por:','DNA e RNA','Microtúbulos, microfilamentos e filamentos intermediários','Lipídios e proteínas de membrana','Ribossomos e polissomos','B'),
('Qual organela armazena e libera cálcio, importante para contração muscular?','Mitocôndria','Retículo endoplasmático liso','Núcleo','Vacúolo','B'),
('A teoria celular foi elaborada principalmente por:','Darwin e Wallace','Schleiden, Schwann e Virchow','Watson e Crick','Mendel e Morgan','B'),
('O que são células-tronco?','Células especializadas em produzir anticorpos','Células indiferenciadas capazes de originar diferentes tipos celulares','Células responsáveis pela contração muscular','Células que formam o tecido nervoso','B'),
('A difusão simples ocorre:','Do meio menos concentrado para o mais concentrado','Do meio mais concentrado para o menos concentrado','Apenas com gasto de energia','Somente em soluções hipotônicas','B'),
('Qual é a função do centrossomo/centríolo?','Síntese de proteínas','Organização do fuso mitótico durante a divisão celular','Digestão de substâncias','Armazenamento de lipídios','B'),
('O transporte ativo de substâncias pela membrana plasmática:','Ocorre a favor do gradiente de concentração','Não requer energia','Ocorre contra o gradiente de concentração e requer energia','É exclusivo de células vegetais','C'),
('Qual estrutura contém o material genético (DNA) nas células procariontes?','Núcleo definido','Nucleoide (região nuclear)','Mitocôndria','Ribossomo','B'),
('A envoltura nuclear é formada por:','Uma camada simples de membrana','Duas membranas lipoproteicas com poros nucleares','Apenas proteínas fibrosas','Uma membrana de celulose','B'),
('O que é pinocitose?','Englobamento de partículas sólidas','Englobamento de líquidos pela célula','Liberação de substâncias para fora da célula','Produção de proteínas','B'),
('Qual dos seguintes NÃO é uma organela membranosa?','Mitocôndria','Lisossomo','Ribossomo','Complexo de Golgi','C'),
('Em células animais, os vacúolos são:','Grandes e permanentes','Pequenos e temporários','Ausentes completamente','Responsáveis pela fotossíntese','B'),
('A cromatina é formada por:','RNA e proteínas ribossômicas','DNA e proteínas histonas','Lipídios e carboidratos','RNA e lipídios','B'),
('O que acontece com uma célula colocada em solução hipertônica?','A célula incha (turgescência)','A célula se mantém igual','A célula murcha (plasmólise)','A célula se divide','C'),
('Qual organela é exclusiva das células vegetais, responsável pelo armazenamento de água?','Lisossomo','Mitocôndria','Vacúolo central','Centríolo','C'),
('O glicocalice é:','Uma camada de lipídios externos','Uma camada de carboidratos na face externa da membrana','O núcleo da célula','Uma proteína intracelular','B'),
('A respiração celular aeróbica ocorre em qual organela?','Cloroplasto','Ribossomo','Mitocôndria','Núcleo','C'),
('O que é endocitose?','Liberação de substâncias para fora da célula','Ingestão de substâncias pela célula através de vesículas','Síntese de proteínas no retículo','Replicação do DNA','B'),
('Qual é o modelo aceito para a estrutura da membrana plasmática?','Modelo do sanduíche','Modelo do mosaico fluido','Modelo rígido','Modelo cristalino','B'),
('Nas mitocôndrias, o ATP é sintetizado principalmente:','Na matriz mitocondrial por glicólise','Na crista mitocondrial pela ATP-sintase','No espaço intermembranar','Na membrana externa','B'),
('Os peroxissomos são organelas que:','Sintetizam proteínas','Neutralizam substâncias tóxicas usando peróxido de hidrogênio','Armazenam pigmentos','Realizam fotossíntese','B'),
('O retículo endoplasmático liso é responsável por:','Síntese de proteínas para exportação','Síntese de lipídios e detoxificação','Produção de ribossomos','Digestão celular','B'),
('Qual é a função das proteínas integrais da membrana plasmática?','Apenas estrutural','Transporte de substâncias, receptores e comunicação celular','Somente síntese proteica','Produção de energia','B'),
('O que é a teoria endossimbiótica?','Teoria sobre a origem dos vírus','Teoria que propõe que mitocôndrias e cloroplastos foram procariontes ancestrais','Teoria sobre reprodução celular','Teoria sobre a origem dos ribossomos','B'),
('As junções comunicantes (gap junctions) permitem:','A célula engolir partículas','Comunicação direta entre citoplasmas de células adjacentes','A divisão celular','A síntese de proteínas','B'),
('O que é apoptose?','Divisão celular por mitose','Morte celular programada','Crescimento celular descontrolado','Fusão de células','B'),
('Qual estrutura direciona proteínas recém-sintetizadas para o retículo endoplasmático?','Sequência sinal (peptídeo sinal)','Nucléolo','Centríolo','Complexo de Golgi','A'),
('A mitose resulta em:','Células com metade do número de cromossomos','Células geneticamente idênticas à célula-mãe','Gametas','Três células-filhas','B'),
('Os cromossomos são mais visíveis durante qual fase da mitose?','Interfase','Telófase','Metáfase','Citocinese','C'),
('O que é meiose?','Divisão que duplica o número de cromossomos','Divisão que reduz à metade o número de cromossomos, formando gametas','Divisão exclusiva de células nervosas','Divisão que gera células somáticas','B'),
('O ciclo celular é composto por:','Apenas mitose e citocinese','Interfase (G1, S, G2) e fase M (mitose)','Apenas G1 e G2','Síntese de DNA e apoptose','B'),
('Qual molécula leva as informações genéticas do núcleo até os ribossomos?','DNA','RNA mensageiro (mRNA)','RNA ribossômico (rRNA)','RNA transportador (tRNA)','B'),
('A turgescência em células vegetais ocorre quando a célula é colocada em solução:','Hipertônica','Isotônica','Hipotônica','Neutra','C'),
('A principal diferença entre células animais e vegetais é:','Células animais têm mitocôndrias, vegetais não','Células vegetais possuem parede celular, cloroplastos e vacúolo central','Células animais possuem núcleo, vegetais não','Células vegetais não realizam respiração celular','B'),
('A especialização das células em diferentes tipos (neurônio, hemácia, etc.) é chamada de:','Mitose','Meiose','Diferenciação celular','Apoptose','C');

SELECT CONCAT('Questões inseridas: ', COUNT(*)) AS status FROM questoes;
