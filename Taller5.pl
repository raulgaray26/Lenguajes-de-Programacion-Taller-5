% --- HECHOS (Base de Conocimiento) ---
personaje('Elara',5,100).
personaje('Kael',3,80).
personaje('Rin',7,120).

% b) NUEVOS JUGADORES
personaje('Alex',4,90).
personaje('Steve',8,150).
personaje('Raúl',2,60).

mision(m1,'Bosque de Sombras',2,50).
mision(m2,'Cueva del Dragón',5,120).
mision(m3,'Torre Arcana',7,200).

inventario('Elara',[espada,escudo,pocion]).
inventario('Kael',[arco,flechas]).
inventario('Rin',[varita,grimorio,pocion,amuleto]).

% NUEVOS INVENTARIOS
inventario('Alex',[daga,pocion]).
inventario('Steve',[hacha,escudo]).
inventario('Notch',[latigo,pocion]).

requiere(m2,escudo).
requiere(m2,pocion).
requiere(m3,grimorio).
requiere(m3,pocion).

% c) 3 ENEMIGOS
enemigo('Esqueleto',30).
enemigo('Zombie',80).
enemigo('Dragon',200).

% d) DAÑO DE LAS ARMAS
arma(espada,25).
arma(arco,15).
arma(varita,30).
arma(daga,10).
arma(hacha,40).
arma(latigo,5).

% --- REGLAS ARITMÉTICAS Y RECURSIVAS ---
% 1. Verificación de nivel (Operador relacional >=)
puede_aceptar(Personaje,ID_Mision):-
    personaje(Personaje,Nivel,_),
    mision(ID_Mision,_,Dificultad,_),
    Nivel>=Dificultad.

% 2. Cálculo recursivo de XP acumulada (Patrón factorial de 2.1)
% Case base: 0 misiones = 0 XP
xp_acumulada(0,0).
% Paso recursivo: XP(N) = XP(N-1) + (30 * N)
xp_acumulada(N,Total):-
    N>0,
    N1 is N-1,
    xp_acumulada(N1,Prev),
    Total is Prev + (30*N).

% 3. Verificación de inventario con member/2
tiene_requerido(Personaje,Objeto):-
    inventario(Personaje,Lista),
    member(Objeto,Lista).

% NUEVAS REGLAS literal a y e
% Obtener el daño del arma
tiene_arma(Personaje,Arma,Danio):-
    inventario(Personaje,Objetos),
    member(Arma,Objetos),
    arma(Arma,Danio).

% Ataque individual
ataque_individual(Personaje,Enemigo,MensajeFinal):-
    enemigo(Enemigo,VidaEnemigo),
    tiene_arma(Personaje,Arma,Danio),
    VidaRestante is VidaEnemigo - Danio,
    (VidaRestante =< 0 ->
        atomic_list_concat(['ACIERTO:',Personaje, 'ataca con su', Arma, 'haciendo', Danio, 'de daño y ELIMINA al', Enemigo], ' ', MensajeFinal)
    ;
        atomic_list_concat(['FALLIDO:', Personaje, 'ataca con su', Arma, 'pero el', Enemigo, 'sobrevive con', VidaRestante, 'de vida'], ' ', MensajeFinal)
    ).

% Suma de daño de varios jugadores (forma recursiva)
danio_grupo([],0).
danio_grupo([P|Resto], TotalDanio):-
    tiene_arma(P,_,DanioP),
    danio_grupo(Resto, DanioResto),
    TotalDanio is DanioP + DanioResto.

% Ataque grupal
ataque_grupal(Grupo,Enemigo,MensajeFinal):-
    enemigo(Enemigo,VidaEnemigo),
    danio_grupo(Grupo,DanioTotal),
    VidaRestante is VidaEnemigo - DanioTotal,
    (VidaRestante =< 0 ->
        atomic_list_concat(['VICTORIA GRUPAL: El equipo hizo un ataque combinado de', DanioTotal, 'de puntos de daño, ELIMINANDO al',Enemigo], ' ', MensajeFinal)
    ;
        atomic_list_concat(['DERROTA GRUPAL: El equipo hizo', DanioTotal, 'de puntos de daño, pero el',Enemigo,'sobrevivió al ataque con', VidaRestante, 'puntos de vida'], ' ', MensajeFinal)
    ).

% --- REGLAS DE UNIFICACION Y COMPARACION ---
% 1. Detectar personajes del mismo nivel exacto (vs unificación)
mismo_nivel(P1,P2):-
    personaje(P1,N,_),
    personaje(P2,N,_),
    P1 \== P2.

% 2. Validar balance aritmético estricto
es_balanceado(Personaje):-
    personaje(Personaje,_,Vida),
    Vida =:=100.

% 3. Ejemplo controlado de error

% --- PROCESAMIENTO DE LISTAS Y NLP ---
% 1. Fusionar inventarios de dos personajes usando append/3 (2.3)
fusionar_equipo(P1, P2, EquipoFusionado) :-
    inventario(P1, L1),
    inventario(P2, L2),
    append(L1, L2, EquipoFusionado).

% 2. Base de conjugación (Adaptación directa de conjugar_verbo/5 en 2.3)
tiempo(presente). tiempo(pasado). tiempo(futuro).
persona(primera). persona(segunda). persona(tercera).
numero(singular). numero(plural).

ser(presente, tercera, singular, "es").
ser(pasado, tercera, singular, "fue").
ser(futuro, tercera, singular, "será").
ser(presente, primera, singular, "soy").
ser(presente, primera, plural, "somos").
ser(presente, tercera, plural, "son").

% 3. Regla de inferencia con estructura condicional (2.3)
conjugar_accion(Verbo, Tiempo, Persona, Numero, Conjugacion) :-
    tiempo(Tiempo), persona(Persona), numero(Numero),
    (  Verbo = "ser" ->
       ser(Tiempo, Persona, Numero, R),
       Conjugacion = R
    ;  Conjugacion = Verbo ). % Si no es "ser", devuelve el infinitivo

todos_pueden_aceptar([], _).
todos_pueden_aceptar([P|Resto], MisionID) :-
    puede_aceptar(P, MisionID),
    todos_pueden_aceptar(Resto, MisionID).

% 4. Generación de reporte narrativo
% Caso solitario
generar_reporte([Personaje], MisionID, Mensaje) :-
    puede_aceptar(Personaje, MisionID),
    mision(MisionID, Nombre, _, XP),
    conjugar_accion("ser", presente, tercera, singular, FormaVerbal),
    atomic_list_concat([Personaje, FormaVerbal, "capaz de completar", Nombre, "por", XP, "XP"], ' ', Mensaje).

% Caso en grupo
generar_reporte([P1, P2 | Resto], MisionID, Mensaje) :-
    Personajes = [P1, P2 | Resto],
    todos_pueden_aceptar(Personajes, MisionID),
    mision(MisionID, Nombre, _, XP),
    conjugar_accion("ser", presente, tercera, plural, FormaVerbal),
    atomic_list_concat(Personajes, ', ', NombresConjuntos),
    atomic_list_concat([NombresConjuntos, FormaVerbal, "asignados como escuadrón a la misión", Nombre, "para dividir", XP, "XP"], ' ', Mensaje).