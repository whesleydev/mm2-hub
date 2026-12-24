-- ================================ IDIOMA
local LANG="pt"
local I18N={
en={["Alvos"]="Targets",["Mov"]="Move",["Anti"]="Anti",["Farm"]="Farm",["Combat"]="Combat",["Role"]="Role",["Player"]="Players",["Logs"]="Logs",["Config"]="Config",["Nomes"]="Names",["Caixa"]="Box",["Linhas"]="Lines",["Corpo"]="Body",["Perigo"]="Danger",["Ajuste"]="Tweaks",["Status"]="Status",["Velocidade"]="Speed",["Pulo"]="Jump",["Voo"]="Fly",["Outros"]="Others",["Teleporte"]="Teleport",["Protecao"]="Protection",["Info"]="Info",["Moeda"]="Coins",["Auto farm"]="Auto farm",["Acoes"]="Actions",["Arma"]="Weapon",["Fuga"]="Escape",["Ajuda por papel"]="Role helper",["Servidor"]="Server",["Terminal"]="Terminal",["Dump"]="Dump",["Sistema"]="System",["Tamanho"]="Size",["Tema"]="Theme",["Idioma"]="Language",["Nome"]="Name",["Role"]="Role",["Distancia"]="Distance",["Barra de vida"]="Health bar",["Esqueleto"]="Skeleton",["Snapline"]="Snapline",["Ponto na cabeca"]="Head dot",["Chams"]="Chams",["Cor por role"]="Color by role",["Revelar assassino"]="Reveal murderer",["Tipo de caixa"]="Box type",["Distancia maxima"]="Max distance",["Espessura"]="Thickness",["WalkSpeed"]="WalkSpeed",["JumpPower"]="JumpPower",["Pulo infinito"]="Infinite jump",["Auto bomb jump"]="Auto bomb jump",["Wallhop"]="Wallhop",["Voar (botoes na tela)"]="Fly (on-screen buttons)",["Velocidade do voo"]="Fly speed",["Noclip"]="Noclip",["Ghost"]="Ghost",["Anti AFK"]="Anti AFK",["Anti Void"]="Anti Void",["Anti Fling"]="Anti Fling",["Coin ESP"]="Coin ESP",["Auto coletar"]="Auto collect",["Raio de coleta"]="Collect radius",["Auto farm (subsolo)"]="Auto farm (underground)",["Altura do subsolo"]="Underground height",["Modo de movimento"]="Travel mode",["Farm seguro"]="Safe farm",["Raio de seguranca"]="Safety radius",["Auto equipar"]="Auto equip",["Auto golpe"]="Auto swing",["Fugir do assassino"]="Flee murderer",["Raio de fuga"]="Flee radius",["Aimbot cabeca (HS)"]="Aimbot head",["Auto mira"]="Auto aim",["Auto atirar / golpear"]="Auto shoot / swing",["Auto kill (teleporte + golpe)"]="Auto kill (tp + hit)",["Fugir do xerife (assassino)"]="Flee sheriff",["Alcance da mira"]="Aim range",["Alcance do auto kill"]="Kill range",["Pequeno"]="Small",["Medio"]="Medium",["Grande"]="Large",["Escuro"]="Dark",["Ametista"]="Amethyst",["Rosa"]="Rose",["Ciano"]="Aqua",["Claro"]="Light",["Escurissimo"]="Darker",["Reset ESP"]="Reset ESP",["Desligar tudo"]="Unload all",["Copiar logs"]="Copy logs",["Limpar logs"]="Clear logs",["Logar lista"]="Log list",["Descobrir funcoes"]="Discover functions",["Lista de players"]="Player list"},
es={["Alvos"]="Objetivos",["Mov"]="Mov",["Anti"]="Anti",["Farm"]="Farmear",["Combat"]="Combate",["Role"]="Rol",["Player"]="Jugadores",["Logs"]="Registros",["Config"]="Ajustes",["Nomes"]="Nombres",["Caixa"]="Caja",["Linhas"]="Lineas",["Corpo"]="Cuerpo",["Perigo"]="Peligro",["Ajuste"]="Ajuste",["Status"]="Estado",["Velocidade"]="Velocidad",["Pulo"]="Salto",["Voo"]="Vuelo",["Outros"]="Otros",["Teleporte"]="Teletransporte",["Protecao"]="Proteccion",["Info"]="Info",["Moeda"]="Monedas",["Auto farm"]="Auto farmeo",["Acoes"]="Acciones",["Arma"]="Arma",["Fuga"]="Huida",["Ajuda por papel"]="Ayuda por rol",["Servidor"]="Servidor",["Terminal"]="Terminal",["Dump"]="Volcar",["Sistema"]="Sistema",["Tamanho"]="Tamano",["Tema"]="Tema",["Idioma"]="Idioma",["Nome"]="Nombre",["Distancia"]="Distancia",["Barra de vida"]="Vida",["Esqueleto"]="Esqueleto",["Ponto na cabeca"]="Punto cabeza",["Chams"]="Chams",["Cor por role"]="Color por rol",["Revelar assassino"]="Revelar asesino",["Tipo de caixa"]="Tipo de caja",["Distancia maxima"]="Distancia max",["Espessura"]="Grosor",["Pulo infinito"]="Salto infinito",["Voar (botoes na tela)"]="Volar (botones)",["Velocidade do voo"]="Velocidad vuelo",["Noclip"]="Atravesar",["Ghost"]="Fantasma",["Anti AFK"]="Anti AFK",["Anti Void"]="Anti vacio",["Anti Fling"]="Anti fling",["Coin ESP"]="ESP monedas",["Auto coletar"]="Auto recoger",["Raio de coleta"]="Radio",["Auto farm (subsolo)"]="Auto farm (bajo suelo)",["Altura do subsolo"]="Altura subsuelo",["Modo de movimento"]="Modo movimiento",["Farm seguro"]="Farm seguro",["Raio de seguranca"]="Radio seguro",["Auto equipar"]="Auto equipar",["Auto golpe"]="Auto golpe",["Fugir do assassino"]="Huir asesino",["Raio de fuga"]="Radio huida",["Aimbot cabeca (HS)"]="Aimbot cabeza",["Auto mira"]="Auto punteria",["Auto atirar / golpear"]="Auto disparar",["Auto kill (teleporte + golpe)"]="Auto kill (tp)",["Fugir do xerife (assassino)"]="Huir sheriff",["Alcance da mira"]="Alcance mira",["Alcance do auto kill"]="Alcance kill",["Pequeno"]="Pequeno",["Medio"]="Medio",["Grande"]="Grande",["Escuro"]="Oscuro",["Ametista"]="Amatista",["Rosa"]="Rosa",["Ciano"]="Aqua",["Claro"]="Claro",["Escurissimo"]="Muy oscuro",["Reset ESP"]="Reset ESP",["Desligar tudo"]="Apagar todo",["Copiar logs"]="Copiar",["Limpar logs"]="Limpiar",["Logar lista"]="Registrar lista",["Descobrir funcoes"]="Descubrir funciones",["Lista de players"]="Lista jugadores"},
fr={["Alvos"]="Cibles",["Mov"]="Mouv",["Anti"]="Anti",["Farm"]="Farm",["Combat"]="Combat",["Role"]="Role",["Player"]="Joueurs",["Logs"]="Logs",["Config"]="Config",["Nomes"]="Noms",["Caixa"]="Boite",["Linhas"]="Lignes",["Corpo"]="Corps",["Perigo"]="Danger",["Ajuste"]="Reglages",["Status"]="Statut",["Velocidade"]="Vitesse",["Pulo"]="Saut",["Voo"]="Vol",["Outros"]="Autres",["Teleporte"]="Teleport",["Protecao"]="Protection",["Moeda"]="Pieces",["Auto farm"]="Auto farm",["Acoes"]="Actions",["Arma"]="Arme",["Fuga"]="Fuite",["Ajuda por papel"]="Aide par role",["Servidor"]="Serveur",["Terminal"]="Terminal",["Sistema"]="Systeme",["Tamanho"]="Taille",["Tema"]="Theme",["Idioma"]="Langue",["Nome"]="Nom",["Distancia"]="Distance",["Esqueleto"]="Squelette",["Ponto na cabeca"]="Point tete",["Cor por role"]="Couleur par role",["Revelar assassino"]="Reveler meurtrier",["Tipo de caixa"]="Type de boite",["Distancia maxima"]="Distance max",["Espessura"]="Epaisseur",["Pulo infinito"]="Saut infini",["Voar (botoes na tela)"]="Voler (boutons)",["Velocidade do voo"]="Vitesse vol",["Noclip"]="Noclip",["Ghost"]="Fantome",["Anti AFK"]="Anti AFK",["Anti Void"]="Anti vide",["Anti Fling"]="Anti fling",["Coin ESP"]="ESP pieces",["Auto coletar"]="Auto collecte",["Raio de coleta"]="Rayon",["Auto farm (subsolo)"]="Auto farm (sous-sol)",["Altura do subsolo"]="Hauteur sous-sol",["Modo de movimento"]="Mode deplacement",["Farm seguro"]="Farm sur",["Raio de seguranca"]="Rayon securite",["Auto equipar"]="Auto equiper",["Auto golpe"]="Auto frappe",["Fugir do assassino"]="Fuir le meurtrier",["Raio de fuga"]="Rayon fuite",["Aimbot cabeca (HS)"]="Aimbot tete",["Auto mira"]="Auto visee",["Auto atirar / golpear"]="Auto tir",["Auto kill (teleporte + golpe)"]="Auto kill (tp)",["Fugir do xerife (assassino)"]="Fuir le sherif",["Alcance da mira"]="Portee visee",["Alcance do auto kill"]="Portee kill",["Pequeno"]="Petit",["Medio"]="Moyen",["Grande"]="Grand",["Escuro"]="Sombre",["Ametista"]="Amethyste",["Rosa"]="Rose",["Claro"]="Clair",["Reset ESP"]="Reset ESP",["Desligar tudo"]="Tout couper",["Copiar logs"]="Copier",["Limpar logs"]="Effacer",["Logar lista"]="Logger liste",["Descobrir funcoes"]="Decouvrir fonctions",["Lista de players"]="Liste joueurs"},
it={["Alvos"]="Bersagli",["Mov"]="Mov",["Anti"]="Anti",["Farm"]="Farm",["Combat"]="Combattimento",["Role"]="Ruolo",["Player"]="Giocatori",["Logs"]="Log",["Config"]="Config",["Nomes"]="Nomi",["Caixa"]="Riquadro",["Linhas"]="Linee",["Corpo"]="Corpo",["Perigo"]="Pericolo",["Ajuste"]="Regola",["Status"]="Stato",["Velocidade"]="Velocita",["Pulo"]="Salto",["Voo"]="Volo",["Outros"]="Altro",["Teleporte"]="Teletrasporto",["Protecao"]="Protezione",["Moeda"]="Monete",["Acoes"]="Azioni",["Arma"]="Arma",["Fuga"]="Fuga",["Servidor"]="Server",["Sistema"]="Sistema",["Tamanho"]="Dimensione",["Tema"]="Tema",["Idioma"]="Lingua",["Nome"]="Nome",["Distancia"]="Distanza",["Esqueleto"]="Scheletro",["Cor por role"]="Colore per ruolo",["Revelar assassino"]="Rivela assassino",["Tipo de caixa"]="Tipo riquadro",["Distancia maxima"]="Distanza max",["Espessura"]="Spessore",["Pulo infinito"]="Salto infinito",["Velocidade do voo"]="Velocita volo",["Auto coletar"]="Auto raccolta",["Farm seguro"]="Farm sicuro",["Aimbot cabeca (HS)"]="Aimbot testa",["Auto mira"]="Auto mira",["Pequeno"]="Piccolo",["Medio"]="Medio",["Grande"]="Grande",["Escuro"]="Scuro",["Rosa"]="Rosa",["Reset ESP"]="Reset ESP",["Desligar tudo"]="Spegni tutto"},
zh={["Alvos"]="目标",["Mov"]="移动",["Anti"]="防护",["Farm"]="刷取",["Combat"]="战斗",["Role"]="角色",["Player"]="玩家",["Logs"]="日志",["Config"]="设置",["Nomes"]="名称",["Caixa"]="方框",["Linhas"]="线条",["Corpo"]="身体",["Perigo"]="危险",["Ajuste"]="调整",["Status"]="状态",["Velocidade"]="速度",["Pulo"]="跳跃",["Voo"]="飞行",["Outros"]="其他",["Teleporte"]="传送",["Protecao"]="保护",["Moeda"]="金币",["Acoes"]="操作",["Arma"]="武器",["Fuga"]="逃跑",["Servidor"]="服务器",["Sistema"]="系统",["Tamanho"]="大小",["Tema"]="主题",["Idioma"]="语言",["Nome"]="名字",["Distancia"]="距离",["Esqueleto"]="骨骼",["Ponto na cabeca"]="头部点",["Cor por role"]="按角色着色",["Revelar assassino"]="标记杀手",["Tipo de caixa"]="方框类型",["Distancia maxima"]="最大距离",["Espessura"]="粗细",["Pulo infinito"]="无限跳",["Velocidade do voo"]="飞行速度",["Auto coletar"]="自动收集",["Farm seguro"]="安全刷取",["Aimbot cabeca (HS)"]="爆头自瞄",["Auto mira"]="自动瞄准",["Pequeno"]="小",["Medio"]="中",["Grande"]="大",["Escuro"]="深色",["Rosa"]="粉色",["Reset ESP"]="重置ESP",["Desligar tudo"]="全部关闭"},
de={["Alvos"]="Ziele",["Mov"]="Bewegung",["Anti"]="Schutz",["Farm"]="Farmen",["Combat"]="Kampf",["Role"]="Rolle",["Player"]="Spieler",["Logs"]="Logs",["Config"]="Einstellungen",["Nomes"]="Namen",["Caixa"]="Box",["Linhas"]="Linien",["Corpo"]="Korper",["Perigo"]="Gefahr",["Ajuste"]="Feinjustierung",["Status"]="Status",["Velocidade"]="Tempo",["Pulo"]="Sprung",["Voo"]="Flug",["Outros"]="Andere",["Teleporte"]="Teleport",["Protecao"]="Schutz",["Moeda"]="Munzen",["Arma"]="Waffe",["Fuga"]="Flucht",["Servidor"]="Server",["Sistema"]="System",["Tamanho"]="Grosse",["Tema"]="Thema",["Idioma"]="Sprache",["Nome"]="Name",["Distancia"]="Distanz",["Esqueleto"]="Skelett",["Cor por role"]="Farbe nach Rolle",["Revelar assassino"]="Morder zeigen",["Distancia maxima"]="Max Distanz",["Espessura"]="Dicke",["Pulo infinito"]="Unendlich springen",["Velocidade do voo"]="Flugtempo",["Auto coletar"]="Auto sammeln",["Farm seguro"]="Sicheres Farmen",["Aimbot cabeca (HS)"]="Aimbot Kopf",["Auto mira"]="Auto Zielen",["Pequeno"]="Klein",["Medio"]="Mittel",["Grande"]="Gross",["Escuro"]="Dunkel",["Rosa"]="Rosa",["Reset ESP"]="ESP Reset",["Desligar tudo"]="Alles aus"},
ru={["Alvos"]="Цели",["Mov"]="Движение",["Anti"]="Защита",["Farm"]="Фарм",["Combat"]="Бой",["Role"]="Роль",["Player"]="Игроки",["Logs"]="Логи",["Config"]="Настройки",["Nomes"]="Имена",["Caixa"]="Бокс",["Linhas"]="Линии",["Corpo"]="Тело",["Perigo"]="Опасность",["Ajuste"]="Настройка",["Status"]="Статус",["Velocidade"]="Скорость",["Pulo"]="Прыжок",["Voo"]="Полет",["Outros"]="Прочее",["Teleporte"]="Телепорт",["Protecao"]="Защита",["Moeda"]="Монеты",["Arma"]="Оружие",["Fuga"]="Побег",["Servidor"]="Сервер",["Sistema"]="Система",["Tamanho"]="Размер",["Tema"]="Тема",["Idioma"]="Язык",["Nome"]="Имя",["Distancia"]="Дистанция",["Esqueleto"]="Скелет",["Cor por role"]="Цвет по роли",["Revelar assassino"]="Показать убийцу",["Distancia maxima"]="Макс дистанция",["Espessura"]="Толщина",["Pulo infinito"]="Бесконечный прыжок",["Velocidade do voo"]="Скорость полета",["Auto coletar"]="Авто сбор",["Farm seguro"]="Безопасный фарм",["Aimbot cabeca (HS)"]="Аимбот в голову",["Auto mira"]="Автоприцел",["Pequeno"]="Малый",["Medio"]="Средний",["Grande"]="Большой",["Escuro"]="Темная",["Rosa"]="Роза",["Reset ESP"]="Сброс ESP",["Desligar tudo"]="Выключить все"},
}
local I18N_EXTRA={
en={["MIRA"]="AIM",["Estilo de mira"]="Aim style",["Suavidade"]="Smoothness",["HITBOX INIMIGO"]="ENEMY HITBOX",["Expandir hitbox"]="Expand hitbox",["Tamanho da hitbox"]="Hitbox size",["Parte da hitbox"]="Hitbox part",["Cabeca"]="Head",["Auto"]="Auto",["Suave"]="Smooth",["Insta"]="Instant",["Ambos"]="Both",["So no assassino"]="Murderer only",["EXTRAS"]="EXTRAS",["Kill Aura"]="Kill Aura",["Raio do Kill Aura"]="Kill Aura range",["Reach (x raio)"]="Reach (x range)",["Reach x"]="Reach x",["Notificador de assassino"]="Murderer notifier",["Fling no assassino"]="Fling murderer",["Auto pegar arma caida"]="Auto pick dropped gun",["PERSEGUIR"]="FOLLOW",["Perseguir alvo"]="Follow target",["Alvo"]="Target",["Hitbox do inimigo"]="Enemy hitbox"},
es={["MIRA"]="PUNTERIA",["Estilo de mira"]="Estilo de punteria",["Suavidade"]="Suavidad",["HITBOX INIMIGO"]="HITBOX ENEMIGO",["Expandir hitbox"]="Expandir hitbox",["Tamanho da hitbox"]="Tamano hitbox",["Parte da hitbox"]="Parte hitbox",["Cabeca"]="Cabeza",["Auto"]="Auto",["Suave"]="Suave",["Insta"]="Insta",["Ambos"]="Ambos",["So no assassino"]="Solo asesino",["EXTRAS"]="EXTRAS",["Kill Aura"]="Kill Aura",["Raio do Kill Aura"]="Radio Kill Aura",["Reach (x raio)"]="Reach (x radio)",["Reach x"]="Reach x",["Notificador de assassino"]="Aviso de asesino",["Fling no assassino"]="Fling al asesino",["Auto pegar arma caida"]="Auto recoger arma",["PERSEGUIR"]="SEGUIR",["Perseguir alvo"]="Seguir objetivo",["Alvo"]="Objetivo",["Hitbox do inimigo"]="Hitbox del enemigo"},
fr={["MIRA"]="VISEE",["Estilo de mira"]="Style de visee",["Suavidade"]="Douceur",["HITBOX INIMIGO"]="HITBOX ENNEMI",["Expandir hitbox"]="Agrandir hitbox",["Tamanho da hitbox"]="Taille hitbox",["Parte da hitbox"]="Partie hitbox",["Cabeca"]="Tete",["Auto"]="Auto",["Suave"]="Doux",["Insta"]="Instant",["Ambos"]="Les deux",["So no assassino"]="Meurtrier seul",["EXTRAS"]="EXTRAS",["Kill Aura"]="Kill Aura",["Raio do Kill Aura"]="Portee Kill Aura",["Reach (x raio)"]="Reach (x portee)",["Reach x"]="Reach x",["Notificador de assassino"]="Alerte meurtrier",["Fling no assassino"]="Fling meurtrier",["Auto pegar arma caida"]="Prendre arme tombee",["PERSEGUIR"]="SUIVRE",["Perseguir alvo"]="Suivre la cible",["Alvo"]="Cible",["Hitbox do inimigo"]="Hitbox ennemi"},
it={["MIRA"]="MIRA",["Estilo de mira"]="Stile di mira",["Suavidade"]="Morbidezza",["HITBOX INIMIGO"]="HITBOX NEMICO",["Expandir hitbox"]="Espandi hitbox",["Tamanho da hitbox"]="Dimensione hitbox",["Parte da hitbox"]="Parte hitbox",["Cabeca"]="Testa",["Auto"]="Auto",["Suave"]="Morbido",["Insta"]="Istantaneo",["Ambos"]="Entrambi",["So no assassino"]="Solo assassino",["EXTRAS"]="EXTRA",["Kill Aura"]="Kill Aura",["Raio do Kill Aura"]="Raggio Kill Aura",["Reach (x raio)"]="Reach (x raggio)",["Reach x"]="Reach x",["Notificador de assassino"]="Avviso assassino",["Fling no assassino"]="Fling assassino",["Auto pegar arma caida"]="Raccogli arma",["PERSEGUIR"]="SEGUIRE",["Perseguir alvo"]="Segui bersaglio",["Alvo"]="Bersaglio",["Hitbox do inimigo"]="Hitbox nemico"},
de={["MIRA"]="ZIELEN",["Estilo de mira"]="Zielstil",["Suavidade"]="Glaette",["HITBOX INIMIGO"]="GEGNER HITBOX",["Expandir hitbox"]="Hitbox vergroessern",["Tamanho da hitbox"]="Hitbox Groesse",["Parte da hitbox"]="Hitbox Teil",["Cabeca"]="Kopf",["Auto"]="Auto",["Suave"]="Sanft",["Insta"]="Sofort",["Ambos"]="Beide",["So no assassino"]="Nur Moerder",["EXTRAS"]="EXTRAS",["Kill Aura"]="Kill Aura",["Raio do Kill Aura"]="Kill Aura Radius",["Reach (x raio)"]="Reach (x Radius)",["Reach x"]="Reach x",["Notificador de assassino"]="Moerder Alarm",["Fling no assassino"]="Moerder Fling",["Auto pegar arma caida"]="Waffe aufheben",["PERSEGUIR"]="FOLGEN",["Perseguir alvo"]="Ziel folgen",["Alvo"]="Ziel",["Hitbox do inimigo"]="Gegner Hitbox"},
ru={["MIRA"]="ПРИЦЕЛ",["Estilo de mira"]="Стиль прицела",["Suavidade"]="Плавность",["HITBOX INIMIGO"]="ХИТБОКС ВРАГА",["Expandir hitbox"]="Увеличить хитбокс",["Tamanho da hitbox"]="Размер хитбокса",["Parte da hitbox"]="Часть хитбокса",["Cabeca"]="Голова",["Auto"]="Авто",["Suave"]="Плавно",["Insta"]="Мгновенно",["Ambos"]="Оба",["So no assassino"]="Только убийца",["EXTRAS"]="ДОПОЛНИТЕЛЬНО",["Kill Aura"]="Kill Aura",["Raio do Kill Aura"]="Радиус Kill Aura",["Reach (x raio)"]="Reach (x радиус)",["Reach x"]="Reach x",["Notificador de assassino"]="Оповещение об убийце",["Fling no assassino"]="Флинг убийцы",["Auto pegar arma caida"]="Подобрать оружие",["PERSEGUIR"]="СЛЕДОВАТЬ",["Perseguir alvo"]="Следовать за целью",["Alvo"]="Цель",["Hitbox do inimigo"]="Хитбокс врага"},
zh={["MIRA"]="瞄准",["Estilo de mira"]="瞄准风格",["Suavidade"]="平滑度",["HITBOX INIMIGO"]="敌人碰撞箱",["Expandir hitbox"]="扩大碰撞箱",["Tamanho da hitbox"]="碰撞箱大小",["Parte da hitbox"]="碰撞箱部位",["Cabeca"]="头部",["Auto"]="自动",["Suave"]="平滑",["Insta"]="立即",["Ambos"]="两者",["So no assassino"]="仅杀手",["EXTRAS"]="额外",["Kill Aura"]="范围攻击",["Raio do Kill Aura"]="范围攻击半径",["Reach (x raio)"]="延长范围",["Reach x"]="延长倍率",["Notificador de assassino"]="杀手提示",["Fling no assassino"]="弹飞杀手",["Auto pegar arma caida"]="自动拾取武器",["PERSEGUIR"]="跟随",["Perseguir alvo"]="跟随目标",["Alvo"]="目标",["Hitbox do inimigo"]="敌人碰撞箱"},
}
for lang,d in pairs(I18N_EXTRA) do
if I18N[lang] then
for k,v in pairs(d) do I18N[lang][k]=v end
end
end

local I18N_EXTRA2={
en={["Silent aim"]="Silent aim",["Auto kill so assassino"]="Prioritize murderers",["Raio de coleta (magnet)"]="Pickup radius (magnet)",["Raio do magnet"]="Magnet radius",["Diagnostico ESP"]="ESP diagnostics",["Skin"]="Skin",["Combo vitoria"]="Win combo",["Dump remotes"]="Dump remotes"},
es={["Silent aim"]="Punteria silenciosa",["Auto kill so assassino"]="Priorizar asesino",["Raio de coleta (magnet)"]="Radio de recogida (iman)",["Raio do magnet"]="Radio del iman",["Diagnostico ESP"]="Diagnostico ESP",["Skin"]="Aspecto",["Combo vitoria"]="Combo victoria",["Dump remotes"]="Volcar remotos"},
fr={["Silent aim"]="Visee silencieuse",["Auto kill so assassino"]="Prioriser meurtrier",["Raio de coleta (magnet)"]="Rayon de collecte (aimant)",["Raio do magnet"]="Rayon aimant",["Diagnostico ESP"]="Diagnostic ESP",["Skin"]="Apparence",["Combo vitoria"]="Combo victoire",["Dump remotes"]="Dump remotes"},
it={["Silent aim"]="Mira silenziosa",["Auto kill so assassino"]="Priorita assassino",["Raio de coleta (magnet)"]="Raggio raccolta (magnete)",["Raio do magnet"]="Raggio magnete",["Diagnostico ESP"]="Diagnostica ESP",["Skin"]="Skin",["Combo vitoria"]="Combo vittoria",["Dump remotes"]="Dump remoti"},
de={["Silent aim"]="Stilles Zielen",["Auto kill so assassino"]="Moerder bevorzugen",["Raio de coleta (magnet)"]="Sammelradius (Magnet)",["Raio do magnet"]="Magnetradius",["Diagnostico ESP"]="ESP Diagnose",["Skin"]="Skin",["Combo vitoria"]="Sieg Combo",["Dump remotes"]="Remotes dumpen"},
ru={["Silent aim"]="Тихий прицел",["Auto kill so assassino"]="Приоритет убийце",["Raio de coleta (magnet)"]="Радиус сбора (магнит)",["Raio do magnet"]="Радиус магнита",["Diagnostico ESP"]="Диагностика ESP",["Skin"]="Скин",["Combo vitoria"]="Комбо победы",["Dump remotes"]="Дамп ремоутов"},
zh={["Silent aim"]="静默自瞄",["Auto kill so assassino"]="优先杀手",["Raio de coleta (magnet)"]="拾取半径（磁铁）",["Raio do magnet"]="磁铁半径",["Diagnostico ESP"]="ESP诊断",["Skin"]="皮肤",["Combo vitoria"]="胜利连招",["Dump remotes"]="导出远程"},
}
for lang,d in pairs(I18N_EXTRA2) do
if I18N[lang] then
for k,v in pairs(d) do I18N[lang][k]=v end
end
end

local I18N_EXTRA3={
en={["DUMP"]="DUMP",["Dump"]="Dump",["Remotes"]="Remotes",["Filtro"]="Filter",["Listar remotes"]="List remotes",["Copiar lista"]="Copy list",["Hook: logar FireServer"]="Hook: log FireServer",["Remote do silent (ou *)"]="Silent remote (or *)",["Silent remoto ON"]="Remote silent ON",["Status do hook"]="Hook status",["Limpar logs"]="Clear logs"},
es={["DUMP"]="VOLCAR",["Dump"]="Volcar",["Remotes"]="Remotos",["Filtro"]="Filtro",["Listar remotes"]="Listar remotos",["Copiar lista"]="Copiar lista",["Hook: logar FireServer"]="Hook: registrar FireServer",["Remote do silent (ou *)"]="Remote silent (o *)",["Silent remoto ON"]="Silent remoto ON",["Status do hook"]="Estado hook",["Limpar logs"]="Limpiar logs"},
fr={["DUMP"]="DUMP",["Dump"]="Dump",["Remotes"]="Remotes",["Filtro"]="Filtre",["Listar remotes"]="Lister remotes",["Copiar lista"]="Copier liste",["Hook: logar FireServer"]="Hook: log FireServer",["Remote do silent (ou *)"]="Remote silent (ou *)",["Silent remoto ON"]="Remote silent ON",["Status do hook"]="Etat hook",["Limpar logs"]="Effacer logs"},
it={["DUMP"]="DUMP",["Dump"]="Dump",["Remotes"]="Remoti",["Filtro"]="Filtro",["Listar remotes"]="Elenca remoti",["Copiar lista"]="Copia lista",["Hook: logar FireServer"]="Hook: log FireServer",["Remote do silent (ou *)"]="Remote silent (o *)",["Silent remoto ON"]="Silent remoto ON",["Status do hook"]="Stato hook",["Limpar logs"]="Pulisci log"},
de={["DUMP"]="DUMP",["Dump"]="Dump",["Remotes"]="Remotes",["Filtro"]="Filter",["Listar remotes"]="Remotes listen",["Copiar lista"]="Liste kopieren",["Hook: logar FireServer"]="Hook: FireServer loggen",["Remote do silent (ou *)"]="Silent Remote (oder *)",["Silent remoto ON"]="Remote silent AN",["Status do hook"]="Hook Status",["Limpar logs"]="Logs leeren"},
ru={["DUMP"]="ДАМП",["Dump"]="Дамп",["Remotes"]="Ремоуты",["Filtro"]="Фильтр",["Listar remotes"]="Список ремоутов",["Copiar lista"]="Копировать список",["Hook: logar FireServer"]="Хук: лог FireServer",["Remote do silent (ou *)"]="Ремоут silent (или *)",["Silent remoto ON"]="Silent ремоут ВКЛ",["Status do hook"]="Статус хука",["Limpar logs"]="Очистить логи"},
zh={["DUMP"]="导出",["Dump"]="导出",["Remotes"]="远程",["Filtro"]="筛选",["Listar remotes"]="列出远程",["Copiar lista"]="复制列表",["Hook: logar FireServer"]="钩子：记录FireServer",["Remote do silent (ou *)"]="静默远程（或*）",["Silent remoto ON"]="远程静默开",["Status do hook"]="钩子状态",["Limpar logs"]="清空日志"},
}
local I18N_EXTRA4={
en={["Exploits"]="Exploits",["Atualizacao"]="Update",["Buscar atualizacao"]="Check for update",["Atualizar agora"]="Update now",["Checar ao abrir"]="Check on launch",["Auto pegar arma caida"]="Auto pick gun"},
es={["Exploits"]="Exploits",["Atualizacao"]="Actualizacion",["Buscar atualizacao"]="Buscar actualizacion",["Atualizar agora"]="Actualizar ahora",["Checar ao abrir"]="Revisar al abrir",["Auto pegar arma caida"]="Auto recoger arma"},
fr={["Exploits"]="Exploits",["Atualizacao"]="Mise a jour",["Buscar atualizacao"]="Verifier MAJ",["Atualizar agora"]="Mettre a jour",["Checar ao abrir"]="Verifier au lancement",["Auto pegar arma caida"]="Auto ramasser arme"},
it={["Exploits"]="Exploits",["Atualizacao"]="Aggiornamento",["Buscar atualizacao"]="Cerca aggiornamenti",["Atualizar agora"]="Aggiorna ora",["Checar ao abrir"]="Controlla all'avvio",["Auto pegar arma caida"]="Auto raccogli arma"},
de={["Exploits"]="Exploits",["Atualizacao"]="Update",["Buscar atualizacao"]="Update suchen",["Atualizar agora"]="Jetzt updaten",["Checar ao abrir"]="Beim Start prufen",["Auto pegar arma caida"]="Waffe auto aufheben"},
ru={["Exploits"]="Эксплойты",["Atualizacao"]="Обновление",["Buscar atualizacao"]="Проверить обновление",["Atualizar agora"]="Обновить сейчас",["Checar ao abrir"]="Проверять при запуске",["Auto pegar arma caida"]="Авто подбор оружия"},
zh={["Exploits"]="漏洞",["Atualizacao"]="更新",["Buscar atualizacao"]="检查更新",["Atualizar agora"]="立即更新",["Checar ao abrir"]="启动时检查",["Auto pegar arma caida"]="自动捡枪"},
}
for lang,d in pairs(I18N_EXTRA4) do
if I18N[lang] then
for k,v in pairs(d) do I18N[lang][k]=v end
end
end

for lang,d in pairs(I18N_EXTRA3) do
if I18N[lang] then
for k,v in pairs(d) do I18N[lang][k]=v end
end
end

local LBLREG={}
local T
local function regText(obj,key,upper,pad)
LBLREG[#LBLREG+1]={obj=obj,key=key,upper=upper,pad=pad}
obj.Text=(pad or "")..(upper and string.upper(T(key)) or T(key))
end
T=function(txt)
local d=I18N[LANG]
if d and d[txt] then return d[txt] end
return txt
end
local CANVASBIND={}
local KEYS={}
for _,lang in pairs(I18N) do
for k in pairs(lang) do KEYS[k]=true end
end
for _,d in pairs(I18N_EXTRA) do
for k in pairs(d) do KEYS[k]=true end
end

local TXTORIG=setmetatable({},{__mode="k"})

local function matchKey(txt)
if KEYS[txt] then return txt end
local trimmed=txt:match("^%s*(.-)%s*$") or txt
if KEYS[trimmed] then return trimmed end
for k in pairs(KEYS) do
if string.upper(k)==string.upper(trimmed) then return k end
end
return nil
end

local function translateTree(root)
if not root then return end
for _,d in ipairs(root:GetDescendants()) do
if d:IsA("TextLabel") or d:IsA("TextButton") or d:IsA("TextBox") then
pcall(function()
local orig=TXTORIG[d]
if not orig then
local k=matchKey(d.Text)
if k then
orig=k
TXTORIG[d]=k
end
end
if orig then
local tr=T(orig)
if d:IsA("TextLabel") and d.Text:sub(1,2)=="  " then
d.Text="  "..string.upper(tr)
else
d.Text=tr
end
end
end)
end
end
end

local function applyLang()
if FLUENT_OK and FLUENT_WINDOW and FLUENT_WINDOW.GUI then
pcall(translateTree,FLUENT_WINDOW.GUI)
end
local cg=NIGHT_GUI
if cg then pcall(translateTree,cg) end
for _,fn in ipairs(CANVASBIND) do pcall(fn) end
end

print("[NIGHT] fluent_ok="..tostring(FLUENT_OK))
