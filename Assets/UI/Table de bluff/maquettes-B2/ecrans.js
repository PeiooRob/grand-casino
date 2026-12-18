/* GRAND CASINO — Table de bluff, maquettes B2. Les écrans, dans l'ordre d'une partie.
   Histoire suivie : partie à 4, vous ouvrez le tour 1 ; vous posez un Huit et annoncez « Roi ». */
(function () {
'use strict';
var M = MQ, J = M.J, S = M.S, at = M.at, gl = M.gl, b = M.b, NOMV = M.NOMV;
var MAIN5 = [{ v: '8', s: '♠' }, { v: 'R', s: '♥' }, { v: '10', s: '♦' }, { v: 'D', s: '♣' }, { v: 'A', s: '♠' }];
var MAIN4 = MAIN5.slice(1), MAIN2 = [MAIN5[1], MAIN5[4]];
var ABS = function (j) { return { nom: j.nom, haut: j.haut, peau: j.peau, chev: j.chev, absent: 1 }; };
var VIDE = { vide: 1 };
var OK = ['ok', 'Règle validée'], PROV = ['prov', 'Montants et délais provisoires'], IDEE = ['idee', 'Proposition de B2'];

/* ============ A. ARRIVER ============ */
M.ecran('decouverte', 'A', 'Découvrir la table', {
  scene: function () { return { vue: 'loin', joueurs: [VIDE, J[1], J[2], VIDE], mains: [0, 0, 0, 0] }; },
  ui: function (c) { return `
    <div class="pl toast monte" style="top:1em">◆ Guidage actif : suivez les jalons dorés jusqu’à la table ${b('Arrêter', 'fin', 'G', 'B')}</div>
    <div class="pl deco zb">
      <div class="t-jeu" style="font-size:1.7em">${M.nomJeu()}</div>
      <div class="sur">Table de bluff · Salon des cartes · 2e étage</div><div class="lg"></div>
      <div>2 joueurs sur 4 · <b style="color:var(--ambre)">recherche de joueurs</b></div>
      <div class="mini">Sans mise. On y gagne par l’habileté et la lecture des autres.</div>
      <div class="acts">${b('S’asseoir', 'or', 'E', 'A', 'data-va="attente"')}${b('Comment jouer ?', '', 'H', 'Y', 'data-va="vignettes"')}${b('Observer', 'fin', 'O', 'X', 'data-va="spectateur"')}</div>
    </div>`; },
  notes: { statut: [OK, IDEE],
    but: `Le joueur arrive au 2e étage. Il voit la table, la maîtresse de jeu et les places libres avant de s’engager.`,
    voit: [`L’enseigne du salon, le lutrin de la table (état et places), les jalons dorés du guidage.`, `Trois actions : s’asseoir, comprendre les règles, observer.`],
    regles: [`D-91 : guidage par jalons dorés, fin à l’arrivée ou après 90 s ; ni téléportation ni déplacement automatique.`, `D-83 : le salon des cartes devient l’espace multijoueur.`, `D-94 : aucune offre en Robux à la table.`],
    roblox: [`Lutrin : pièce de marbre noir avec un <code>SurfaceGui</code> ; le serveur donne l’état, le client dessine.`, `Jalons : pièces <code>Neon</code> créées chez le joueur seulement, sans lumière réelle.`, `Invite : <code>ProximityPrompt</code> ou bouton tactile, selon <code>PreferredInput</code>.`],
    cmd: { pc: `<code>E</code> s’asseoir, <code>H</code> règles, <code>O</code> observer.`, tel: `Trois boutons d’au moins 44 px, en bas de l’écran.`, man: `<code>A</code> s’asseoir, <code>Y</code> règles, <code>X</code> observer, <code>B</code> arrêter le guidage.` } }
});

M.ecran('attente', 'A', 'Attendre des joueurs', {
  scene: function () { return { joueurs: [J[0], J[1], VIDE, VIDE], mains: [0, 0, 0, 0] }; },
  ui: function (c) { return `
    ${M.rend(100, 'Indication donnée avant la partie ; elle ne change pas pendant la partie.')}
    ${M.plaques({ joueurs: [J[0], J[1], VIDE, VIDE], libres: 1, roles: { 1: 'prête' }, rolesCl: { 1: 'ok' } })}
    ${M.vic('Bienvenue à la table. Nous commençons dès que deux joueurs sont prêts.')}
    <div class="pl deco zb">
      <div class="sur">En attente de joueurs</div><div class="t-jeu" style="font-size:1.3em">2 joueurs sur 4</div>
      <div class="mini">La partie se joue de 2 à 4. Elle commence quand tous les joueurs assis sont prêts.</div>
      <div class="acts">${b('Je suis prêt', 'or', 'E', 'A', 'data-va="prets"')}${b('Inviter des amis', '', 'I', 'X')}${b('Comment jouer ?', 'fin', 'H', 'Y', 'data-va="vignettes"')}${b('Quitter la table', 'fin', 'Échap', 'B', 'data-va="decouverte"')}</div>
    </div>`; },
  notes: { statut: [OK, PROV],
    but: `Le joueur est assis. Il sait combien de joueurs sont là, peut inviter des amis ou partir librement.`,
    voit: [`Les places libres, l’état de chacun, l’indication de rendement des récompenses.`, `Victoria accueille en une phrase.`],
    regles: [`D-84 : attente active, invitation d’amis, règles, départ libre.`, `D-104 : le rendement est connu avant la partie.`, `D-94 : l’indication reste discrète, ce n’est pas un affichage de pot.`, `Le départ « quand tous les joueurs assis sont prêts » est une proposition de B2.`],
    roblox: [`Sièges : <code>Seat</code> existants du décor, repérés par le contrat entre décor et moteur.`, `Invitation : <code>SocialService:PromptGameInvite</code>.`, `Le rendement n’apparaît qu’à partir de B7 (aucune récompense avant).`],
    cmd: { pc: `<code>E</code> prêt, <code>I</code> inviter, <code>H</code> règles, <code>Échap</code> quitter.`, tel: `Boutons en bas ; le bouton « prêt » est le plus large.`, man: `<code>A</code> prêt, <code>X</code> inviter, <code>Y</code> règles, <code>B</code> quitter.` } }
});

M.ecran('prets', 'A', 'Départ imminent', {
  scene: function () { return { mains: [0, 0, 0, 0] }; },
  ui: function (c) { return `
    ${M.rend(100)}
    ${M.plaques({ roles: { 0: 'prêt', 1: 'prête', 2: 'prêt', 3: 'prêt' }, rolesCl: { 0: 'ok', 1: 'ok', 2: 'ok', 3: 'ok' } })}
    ${M.vic('Tout le monde est prêt. <b>À vous</b> d’ouvrir le premier tour.')}
    <button data-va="distribution" style="position:absolute;left:50%;top:${c.tel ? 46 : 52}%;transform:translate(-50%,-50%);background:none;border:0;text-align:center;cursor:pointer">
      <div class="sur">Départ imminent</div><div class="compte puls">3</div></button>
    <div class="za">${b('Je ne suis pas prêt', 'fin', 'Échap', 'B', 'data-va="attente"')}</div>`; },
  notes: { statut: [OK, IDEE],
    but: `Court décompte avant la distribution. Un joueur peut encore se retirer.`,
    voit: [`L’état « prêt » de chacun, le décompte, le premier annonceur nommé par Victoria.`],
    regles: [`D-97 : le premier annonceur tourne entre les tours ; le siège de départ change entre les parties.`, `Le décompte de 3 s est une proposition de B2.`],
    roblox: [`Le décompte suit l’heure du serveur (<code>workspace:GetServerTimeNow()</code>) : un seul message donne l’instant du départ.`] }
});

M.ecran('distribution', 'A', 'Distribution', {
  scene: function () { return { mains: [0, 5, 5, 5] }; },
  ui: function (c) {
    var h = '<div class="main passif">';
    MAIN5.forEach(function (cd, i) { h += M.carte(cd, 'fixe vol', 'style="animation-delay:' + (i * .13) + 's;--dx:' + ((2 - i) * 3) + 'em;--dy:-26em"'); });
    return `${M.phase('Distribution', 1)}${M.scores([0, 0, 0, 0], 0)}${M.plaques({})}
      ${M.vic('Cinq cartes chacun, trois tours. Bonne partie !')}${h}</div>
      <div class="za">${b('Continuer', 'fin', null, null, 'data-va="annonce"')}</div>`; },
  notes: { statut: [OK],
    but: `Chacun reçoit cinq cartes privées. Les cartes des autres n’ont pas de face chez moi.`,
    voit: [`Sa main, face visible pour lui seul.`, `Les mains des autres, toujours face cachée.`],
    regles: [`D-85 : 32 cartes (7 à l’As, quatre de chaque).`, `D-94 : mélange fait par le serveur seul.`, `D-92 : une carte cachée n’a pas de face chez les autres clients.`],
    roblox: [`Ma main arrive par un message privé (<code>FireClient</code>).`, `Les autres reçoivent seulement « ce joueur a 5 cartes ».`, `Cartes 3D sans face : la valeur n’existe pas sur les autres appareils.`] }
});

/* ============ B. JOUER ============ */
M.ecran('annonce', 'B', 'Annoncer', {
  scene: function () { return { mains: [0, 5, 5, 5] }; },
  ui: function (c, loc) {
    var cd = loc.sel !== undefined ? MAIN5[loc.sel] : null, ok = cd && loc.val, p = '';
    if (ok) p = M.prive(`Votre carte : <b>${NOMV[cd.v]}</b> · vous annoncez : <b>${NOMV[loc.val]}</b> — ${cd.v === loc.val ? 'c’est la vérité' : 'c’est un bluff'}`);
    else p = `<div class="pl toast priv passif">${cd ? 'Choisissez la valeur à annoncer, vraie ou fausse' : 'Choisissez d’abord une carte de votre main'}</div>`;
    return `${M.phase('À vous d’annoncer', 1, 'Lina décidera')}${M.scores([0, 0, 0, 0], 0)}${M.chrono(12, 15, 0)}
      ${M.plaques({ actif: 0, roles: { 0: 'annonce', 1: 'décidera' }, rolesCl: { 1: 'att' } })}
      ${M.main(MAIN5, { sel: loc.sel, nav: 1 })}${M.vals(loc.val)}${p}
      <div class="za">${b('Annoncer', 'or', 'Entrée', 'A', (ok ? '' : 'disabled ') + 'data-va="attente-decision"')}</div>${M.aide([])}`; },
  sur: function (d, loc) { if (d.carte !== undefined) loc.sel = +d.carte; if (d.val) loc.val = d.val; M.rafraichir(); },
  notes: { statut: [OK, PROV],
    but: `Le cœur du jeu : poser une carte face cachée et annoncer une valeur, vraie ou fausse. Essayez : choisissez une carte, puis une valeur.`,
    voit: [`Sa main, les huit valeurs, le temps restant, le nom du joueur qui décidera.`, `Une ligne privée rappelle si l’annonce est vraie ou fausse.`],
    regles: [`D-96 : huit valeurs libres, jamais de bluff forcé.`, `D-97 : aucune valeur préremplie ; Victoria désigne le décideur.`, `D-105 : 15 s pour annoncer (provisoire), trois indicateurs de temps écoulé visibles par le joueur concerné seulement.`],
    roblox: [`Le client envoie « carte n, valeur v ». Le serveur vérifie le tour, la carte et le délai.`, `Aucune animation ne montre la place de la carte dans la main (D-97).`, `Commandes déclarées avec le système d’actions (<code>InputContext</code>, <code>InputAction</code>).`],
    cmd: { pc: `<code>←</code> <code>→</code> choisir la carte, <code>1</code> à <code>8</code> choisir la valeur, <code>Entrée</code> annoncer. La souris marche aussi.`, tel: `Toucher une carte, puis une valeur (cibles de 44 px), puis « Annoncer » sous le pouce droit.`, man: `Croix directionnelle : la carte. <code>LB</code> et <code>RB</code> : la valeur. <code>A</code> : annoncer.` } }
});

M.ecran('attente-decision', 'B', 'L’adversaire décide', {
  scene: function () { return { mains: [0, 5, 5, 5], centre: {}, designe: 1 }; },
  ui: function (c) { return `${M.phase('Lina décide…', 1, 'Votre carte est posée, face cachée')}${M.scores([0, 0, 0, 0], 0)}
    ${M.plaques({ actif: 1, roles: { 0: 'annonce', 1: 'décide' } })}${M.bulle(0, 'Roi !')}
    ${M.vic('<b>Lina</b>, à vous : croyez-vous cette annonce ?')}
    <div class="pl chrono passif" style="${at(S[1].px + 150, S[1].py)};transform:translate(-50%,-50%);padding:.3em">${M.anneau(7, 10)}</div>
    ${M.main(MAIN4, { passif: 1 })}
    ${M.suite([['Elle vous croit', 'cru'], ['Elle vous défie', 'defi']])}`; },
  notes: { statut: [OK],
    but: `Un seul joueur décide. Les autres regardent. Rien ne montre si l’annonce est vraie.`,
    voit: [`Sa carte au centre, face cachée. Le temps de décision de Lina, visible de tous.`],
    regles: [`D-97 : un seul décideur, désigné par Victoria.`, `D-96 : aucun délai, son ni animation ne dépend de la carte posée.`, `D-105 : 10 s pour décider (provisoire).`],
    roblox: [`Victoria tend le bras vers le décideur (<code>IKControl</code>).`, `Le message public a la même forme pour une vérité et pour un bluff.`] }
});

M.ecran('cru', 'B', 'Annonce crue', {
  scene: function () { return { mains: [0, 5, 5, 5], jouees: [[null], [], [], []] }; },
  ui: function (c) { return `${M.phase('Lina croit l’annonce', 1)}${M.scores([0, 0, 0, 0], 1)}
    ${M.plaques({ actif: 1 })}${M.bulle(1, 'Je te crois.')}
    ${M.msg('La carte reste cachée. Aucun point visible n’est marqué.')}
    ${M.prive('Bluff réussi : <b>+1 point secret</b>')}
    ${M.main(MAIN4, { passif: 1 })}${M.suite([['Tour suivant', 'observer']])}`; },
  notes: { statut: [OK],
    but: `Le moment le plus sensible pour la confidentialité : un bluff accepté ne doit jamais se voir.`,
    voit: [`Tous : « La carte reste cachée ».`, `Moi seul : le point secret, dans un message privé, marqué d’un œil.`],
    regles: [`D-97 : bluff cru, 1 point secret pour l’auteur ; vérité crue, personne ne marque.`, `D-89 : rien ne trahit un bluff accepté (animations, sons, Victoria, lumières, récompenses).`],
    roblox: [`Message public identique dans les deux cas, envoyé au même instant.`, `Le point secret part dans un message privé séparé, un peu plus tard, à son seul propriétaire.`, `Aucun attribut répliqué ne porte ce point.`] }
});

M.ecran('defi', 'B', 'Défi et révélation', {
  scene: function (c, loc) { return { mains: [0, 5, 5, 5], centre: loc.vrai ? { v: 'R', rge: 1 } : { v: '8' }, designe: 1 }; },
  ui: function (c, loc) {
    var v = loc.vrai;
    return `${M.phase(v ? 'C’était vrai' : 'Bluff démasqué', 1)}${M.scores(v ? [1, 0, 0, 0] : [0, 1, 0, 0], 0)}
      ${M.plaques({ actif: v ? 0 : 1 })}${M.bulle(1, 'Tu bluffes !')}
      <div class="reveal passif">${M.carte(v ? MAIN5[1] : MAIN5[0], 'grande fixe')}</div>
      ${M.msg(v ? 'Annonce « Roi » : c’était bien un Roi. <b>+1 point pour vous.</b>' : 'Annonce « Roi » : c’était un Huit. <b>+1 point pour Lina.</b>')}
      ${M.main(MAIN4, { passif: 1 })}${M.aide(v ? ['R'] : ['8'])}
      ${M.suite([[v ? 'Voir l’autre cas : bluff démasqué' : 'Voir l’autre cas : vérité défiée', '!bascule'], ['Tour suivant', 'observer']])}`; },
  sur: function (d, loc) { if (d.act === 'bascule') { loc.vrai = !loc.vrai; M.rafraichir(); } },
  notes: { statut: [OK],
    but: `« Tu bluffes ! » retourne la carte. Celui qui avait raison marque un point public.`,
    voit: [`La carte retournée, en grand. Le point public s’ajoute au tableau de tous.`, `La carte révélée rejoint l’aide-mémoire.`],
    regles: [`D-97 : bluff démasqué, 1 point public au défieur ; vérité défiée, 1 point public à l’auteur.`, `D-85 : l’aide-mémoire ne montre que les cartes révélées par un défi.`],
    roblox: [`La valeur de la carte n’est envoyée aux clients qu’à cet instant.`, `Retournement : interpolation côté client, 0,8 s ; un éclat de laiton court (<code>ParticleEmitter:Emit</code>).`] }
});

M.ecran('observer', 'B', 'Regarder les autres', {
  scene: function () { return { mains: [0, 4, 5, 5], jouees: [[{ v: '8' }], [], [], []], centre: {}, designe: 2 }; },
  ui: function (c) { return `${M.phase('Lina annonce à Marco', 1, 'Vous déciderez pour Sacha')}${M.scores([0, 1, 0, 0], 0)}
    ${M.plaques({ actif: 2, roles: { 1: 'annonce', 2: 'décide' } })}${M.bulle(1, 'Neuf !')}
    <div class="pl chrono passif" style="${at(S[2].px - 150, S[2].py)};transform:translate(-50%,-50%);padding:.3em">${M.anneau(9, 10)}</div>
    ${M.main(MAIN4, { passif: 1 })}${M.aide(['8'])}${M.suite([['Votre décision', 'decision']])}`; },
  notes: { statut: [OK],
    but: `Quand ce n’est pas son tour, le joueur suit l’échange et prépare sa prochaine décision.`,
    voit: [`Qui annonce, qui décide, ce qui a été révélé. Sa main reste visible.`],
    regles: [`D-97 : l’ordre visuel des joueurs est fixe ; la rotation n’est pas à apprendre.`],
    roblox: [`L’état public est construit à part de l’état privé, puis diffusé à toute la table et aux spectateurs.`] }
});

M.ecran('decision', 'B', 'Décider', {
  scene: function () { return { mains: [0, 4, 4, 4], jouees: [[{ v: '8' }], [null], [null], []], centre: {}, designe: 0 }; },
  ui: function (c) { return `${M.phase('À vous de décider', 1, 'Sacha annonce une Dame')}${M.scores([0, 1, 0, 0], 0)}
    ${M.chrono(8, 10, 0, { plus: b('+10 s', 'fin', 'P', 'X') })}
    ${M.plaques({ actif: 0, roles: { 3: 'annonce', 0: 'décide' } })}${M.bulle(3, 'Dame !')}
    ${M.main(MAIN4, { passif: 1 })}${M.aide(['8'])}
    <div class="zd">${b('Je te crois', 'or', 'C', 'A', 'data-va="fin-tour"')}${b('Tu bluffes !', 'bord', 'B', 'X', 'data-va="fin-tour"')}</div>`; },
  notes: { statut: [OK, PROV],
    but: `La décision : croire ou défier. Deux grands boutons, rien d’autre.`,
    voit: [`L’annonce, sa propre main, les cartes déjà révélées, le temps restant.`, `Une prolongation de 10 s par partie.`],
    regles: [`D-97 : « Je te crois » ou « Tu bluffes ! ».`, `D-105 : 10 s, une prolongation de 10 s par joueur et par partie (provisoire). Un silence vaut « Je te crois » et compte un temps écoulé.`, `D-85 : ni probabilité, ni conseil.`],
    roblox: [`Le serveur n’accepte la décision que du joueur désigné, une seule fois, dans le délai.`, `Rappel visuel à 5 s, son discret à 3 s, pour le seul joueur concerné.`],
    cmd: { pc: `<code>C</code> croire, <code>B</code> défier, <code>P</code> prolonger.`, tel: `Les deux boutons occupent les coins bas : pouce gauche pour croire, pouce droit pour défier.`, man: `<code>A</code> croire, <code>X</code> défier ou prolonger selon le bouton ciblé.` } }
});

M.ecran('fin-tour', 'B', 'Fin d’un tour', {
  scene: function () { return { mains: [0, 4, 4, 4], jouees: [[{ v: '8' }], [null], [null], [{ v: 'D' }]], sombre: .25 }; },
  ui: function (c) { return `${M.phase('Fin du tour 1', 1)}${M.scores([1, 1, 0, 0], 0)}${M.plaques({})}
    ${M.vic('Deuxième tour : on change de décideur.')}
    <div class="pl deco" style="left:50%;top:${c.tel ? 52 : 56}%;transform:translate(-50%,-50%);padding:1em 1.6em;min-width:26em">
      <div class="sur">Qui décide ?</div>
      <div class="liste-pr">
        <div class="att-t"><span>Tour 1</span><span>le joueur suivant</span></div>
        <div style="color:var(--or)"><span>Tour 2</span><span>le joueur d’en face</span></div>
        <div class="att-t"><span>Tour 3</span><span>le joueur précédent</span></div>
      </div><div class="lg"></div>
      <div class="mini">Au tour 2, Lina ouvre. Vous déciderez pour Marco.</div>
    </div>
    ${M.main(MAIN4, { passif: 1 })}${M.suite([['Fin de partie', 'revelation']])}`; },
  notes: { statut: [OK],
    but: `Entre deux tours, un court rappel : le décideur change, le premier annonceur aussi.`,
    voit: [`Les points publics de chacun, et qui décidera au tour suivant.`],
    regles: [`D-97 : à 4, le suivant, puis le joueur d’en face, puis le précédent. À 3, suivant / précédent / suivant, inversé aux parties paires et aux revanches. En duel, l’adversaire.`, `D-89 : pas de point secret montré en cours de partie.`],
    roblox: [`Le rappel dure 2 s au plus et ne bloque pas la partie.`] }
});

/* ============ C. CONCLURE ============ */
var FINAL = [['Vous', 1, 2, 3, 1], ['Lina', 2, 0, 2, 2], ['Marco', 1, 2, 3, 1], ['Sacha', 1, 0, 1, 0]];
function tableauFinal(o) {
  o = o || {};
  var h = '<table class="tabl"><tr><th>Joueur</th><th>Points publics</th><th>Bluffs réussis</th><th>Total</th><th>Bluffs démasqués</th></tr>';
  FINAL.forEach(function (r, i) {
    h += '<tr class="' + (i === 0 ? 'moi ' : '') + 'monte" style="animation-delay:' + (o.anime ? i * .5 : 0) + 's"><td>' + r[0] + '</td><td class="n">' + r[1] + '</td><td class="n">+ ' + r[2] + '</td><td class="n"><b>' + r[3] + '</b></td><td class="n">' + r[4] + '</td></tr>';
  });
  return h + '</table>';
}

M.ecran('revelation', 'C', 'Révélation finale', {
  scene: function () { return { mains: [0, 2, 2, 2], jouees: [[{ v: '8' }, null, null], [null, { v: '9' }, null], [null, null, { v: 'A' }], [{ v: 'D' }, null, null]], sombre: .45 }; },
  ui: function (c) { return `${M.phase('Révélation des points secrets')}${M.plaques({})}
    ${M.modal(`<div class="sur" style="text-align:center">Fin du troisième tour</div><h4>Les bluffs réussis</h4>${tableauFinal({ anime: 1 })}
      <p class="mini" style="text-align:center">Égalité à 3 points entre vous et Marco, avec un bluff démasqué chacun.<br>Les cartes qui n’ont pas été défiées restent cachées.</p>
      <div class="acts">${b('Mort subite', 'or', 'Entrée', 'A', 'data-va="mort-subite"')}</div>`)}`; },
  notes: { statut: [OK],
    but: `La seule fois où les points secrets apparaissent : 5 à 7 secondes de révélation, puis le classement.`,
    voit: [`Pour chacun : points publics, bluffs réussis, total, bluffs démasqués.`, `Les cartes non défiées ne sont jamais retournées.`],
    regles: [`D-89 : révélation finale de 5 à 7 s.`, `D-87 : départage par le total, puis par les bluffs correctement démasqués.`, `D-86 : le résultat est calculé et enregistré avant d’être montré.`],
    roblox: [`Le serveur fige le résultat à la dernière action résolue, avec l’identifiant de partie.`, `L’affichage est synchronisé avec la phrase de Victoria.`] }
});

M.ecran('mort-subite', 'C', 'Mort subite', {
  scene: function () { return { mains: [0, 2, 2, 2], halos: [0, 2], dore: 1 }; },
  ui: function (c, loc) {
    var cd = loc.sel !== undefined ? MAIN2[loc.sel] : null, ok = cd && loc.val;
    return `${M.phase('Chacun joue une dernière carte', 4, 'Finalistes : vous et Marco')}
      ${M.scores([0, null, 0, null], 0, { titre: 'Mort subite' })}${M.chrono(13, 15, 0)}
      ${M.plaques({ actif: 0, eteints: [1, 3], roles: { 0: 'finaliste', 2: 'finaliste', 1: 'regarde', 3: 'regarde' }, rolesCl: { 1: 'att', 3: 'att' } })}
      ${M.vic('Mort subite : chacun joue une dernière carte.')}
      ${M.main(MAIN2, { sel: loc.sel, nav: 1 })}${M.vals(loc.val)}
      <div class="za">${b('Annoncer', 'or', 'Entrée', 'A', (ok ? '' : 'disabled ') + 'data-va="resultat"')}</div>
      ${M.suite([['Victoire', 'resultat'], ['Égalité parfaite', 'partage']])}`; },
  sur: function (d, loc) { if (d.carte !== undefined) loc.sel = +d.carte; if (d.val) loc.val = d.val; M.rafraichir(); },
  notes: { statut: [OK],
    but: `Un seul tour de plus, entre les seuls finalistes. Les autres regardent.`,
    voit: [`Un halo doré sur les finalistes, des compteurs remis à zéro, les cartes qui restent en main.`],
    regles: [`D-108 : variante A, un tour, finalistes seulement, cartes restantes, compteurs à zéro, décideurs parmi les finalistes.`, `Il faut une avance stricte pour gagner ; sinon la récompense est partagée.`, `Jamais de mort subite sur un score nul.`, `Le compteur de temps écoulés de la partie est conservé.`],
    roblox: [`Halo : une seule lumière de table, étiquetée <code>LumiereCasino</code>, dont la teinte change ; surfaces <code>Neon</code> pour le reste.`, `Révélation abrégée d’environ 3 s à la fin.`] }
});

M.ecran('resultat', 'C', 'Résultat', {
  scene: function () { return { mains: [0, 1, 1, 1], halos: [0], sombre: .5 }; },
  ui: function (c) { return `${M.plaques({ actif: 0 })}
    ${M.modal(`<div class="sur" style="text-align:center">${M.nomJeu()} · mort subite</div><h4>Victoire !</h4>${tableauFinal()}
      <div class="liste-pr"><div><span>Récompense de victoire</span><b style="color:var(--or)">600 Crédits</b></div>
      <div><span>XP de participation</span><b>+ 25 XP</b></div><div><span>Série personnelle à cette table</span><b>2 victoires</b></div></div>
      <div class="acts">${b('Revanche', 'or', 'R', 'A', 'data-va="revanche"')}${b('Quitter la table', 'fin', 'Échap', 'B', 'data-va="decouverte"')}</div>`)}`; },
  notes: { statut: [OK, PROV],
    but: `Victoria nomme le vainqueur ; la récompense s’affiche au même instant.`,
    voit: [`Le classement complet, sa récompense, sa série personnelle.`, `Aucune offre en Robux, aucun bouton d’achat.`],
    regles: [`D-86 : résultat en quatre étapes ; l’identifiant de partie empêche tout double versement.`, `D-109 : la série personnelle est un affichage seulement.`, `D-94 : aucune offre en Robux dans les résultats.`, `Montants provisoires : 150, 340 ou 600 Crédits selon 2, 3 ou 4 joueurs ; rien n’est versé avant B7.`],
    roblox: [`Versement par le module <code>Recompenses</code> existant, inchangé.`, `Effet de victoire court, côté client : éclat de laiton et confettis ivoire (aucun effet payant en V1, D-116).`] }
});

M.ecran('partage', 'C', 'Égalité parfaite', {
  scene: function () { return { mains: [0, 1, 1, 1], halos: [0, 2], sombre: .5 }; },
  ui: function (c) { return `${M.plaques({})}
    ${M.modal(`<div class="sur" style="text-align:center">Après la mort subite</div><h4>Égalité parfaite</h4>
      <p style="text-align:center">Vous et Marco restez à égalité.<br>Une seule récompense de victoire est partagée.</p>
      <div class="liste-pr"><div><span>Votre part</span><b style="color:var(--or)">300 Crédits</b></div><div><span>Part de Marco</span><b>300 Crédits</b></div>
      <div><span>Séries</span><b>conservées</b></div></div>
      <p class="mini" style="text-align:center">Une première place partagée ne compte pas comme victoire de mission.</p>
      <div class="acts">${b('Revanche', 'or', 'R', 'A', 'data-va="revanche"')}${b('Quitter la table', 'fin', 'Échap', 'B', 'data-va="decouverte"')}</div>`)}`; },
  notes: { statut: [OK, PROV],
    but: `Si la mort subite ne départage pas, on partage une récompense, sans tirage au sort.`,
    regles: [`D-87 : partage d’une seule récompense, arrondi inférieur ; jamais de départage aléatoire (D-94).`, `D-88 : premiers ex æquo, séries conservées.`, `D-86 (T1) : une première place partagée ne compte ni pour les missions de victoire ni pour le bonus du jour.`],
    roblox: [`Même circuit de versement que la victoire, avec deux bénéficiaires et le même identifiant de partie.`] }
});

M.ecran('revanche', 'C', 'Revanche', {
  scene: function () { return { joueurs: [J[0], J[1], J[2], VIDE], mains: [0, 0, 0, 0] }; },
  ui: function (c) { return `${M.rend(100)}
    ${M.plaques({ joueurs: [J[0], J[1], J[2], VIDE], libres: 1, roles: { 0: 'prêt', 1: 'prête', 2: '…' }, rolesCl: { 0: 'ok', 1: 'ok', 2: 'att' } })}
    ${M.vic('Une revanche ? La place libre est offerte aux joueurs qui attendent.')}
    <div class="pl deco zb"><div class="sur">Revanche</div><div class="t-jeu" style="font-size:1.3em">Départ dans 12 s</div>
      <div class="mini">Le premier annonceur change. À trois joueurs, l’ordre des décideurs s’inverse.</div>
      <div class="acts">${b('Rejouer', 'or', 'E', 'A', 'data-va="prets"')}${b('Quitter la table', 'fin', 'Échap', 'B', 'data-va="decouverte"')}</div></div>`; },
  notes: { statut: [OK, IDEE],
    but: `Enchaîner sans quitter son siège, ou libérer sa place proprement.`,
    regles: [`D-97 : le siège de départ change entre les parties ; à 3, la rotation s’inverse aux revanches.`, `D-116 : les tables déjà occupées sont favorisées, sans rien imposer.`, `Le délai de 12 s est une proposition de B2.`],
    roblox: [`La place libérée repasse à l’état « dernière place » sur le lutrin et sur le totem du hall.`] }
});

/* ============ D. INCIDENTS ============ */
function temps(n, dernier) {
  var h = '<div class="pl chrono passif" style="' + (MQ.ctx().tel ? 'left:.5em;top:.5em' : 'left:1em;top:1em') + '"><div><div class="mini">Temps écoulés</div><div class="exp">';
  for (var i = 0; i < 3; i++) h += '<i class="' + (i < n ? 'pris' : (i === n && dernier ? 'dernier' : '')) + '"></i>';
  return h + '</div></div></div>';
}
var MIL = { mains: [0, 3, 3, 3], jouees: [[{ v: '8' }, null], [null, null], [null, { v: 'A' }], [{ v: 'D' }, null]] };
function mil(x) { var o = {}, k; for (k in MIL) o[k] = MIL[k]; for (k in x) o[k] = x[k]; return o; }

M.ecran('inactivite-1', 'D', 'Premier temps écoulé', {
  scene: function () { return mil({ centre: null }); },
  ui: function (c) { return `${M.phase('Lina annonce à Sacha', 2)}${M.scores([1, 1, 1, 0], 1)}${temps(1)}${M.plaques({ actif: 1, roles: { 1: 'annonce' } })}
    ${M.msg('Temps écoulé : votre tour est passé, sans carte ni point.', 'alerte')}${M.main(MAIN4.slice(1), { passif: 1 })}${M.suite([['Deuxième temps écoulé', 'inactivite-2']])}`; },
  notes: { statut: [OK, PROV],
    but: `Premier avertissement : discret, sans reproche.`,
    voit: [`Un message court et un premier indicateur rempli, visibles par lui seul.`],
    regles: [`D-105 : trois indicateurs Art déco près du chronomètre, pour le seul joueur concerné ; premier avertissement discret.`, `Une annonce expirée : le tour est passé, sans carte ni point.`, `L’indicateur n’est jamais porté par la couleur seule (une barre le traverse).`],
    roblox: [`Le compteur vit sur le serveur ; les autres joueurs ne le reçoivent pas.`] }
});

M.ecran('inactivite-2', 'D', 'Deuxième temps écoulé', {
  scene: function () { return mil({ sombre: .2 }); },
  ui: function (c) { return `${M.phase('Marco annonce à vous', 2)}${temps(2, 1)}${M.plaques({ actif: 2, roles: { 2: 'annonce' } })}
    <div class="pl deco toast alerte" style="top:${c.tel ? '30%' : '34%'};flex-direction:column;white-space:normal;text-align:center;padding:1em 1.6em;max-width:34em">
      <div class="t-jeu" style="color:var(--ambre)">Deuxième temps écoulé</div>
      <div>Au troisième, vous quitterez cette partie : elle comptera comme une défaite.</div>
      ${b('Je suis là', 'or', 'Entrée', 'A', 'data-va="decision"')}</div>
    ${M.main(MAIN4.slice(1), { passif: 1 })}${M.suite([['Troisième temps écoulé', 'exclusion']])}`; },
  notes: { statut: [OK, PROV],
    but: `Second avertissement : explicite, avant le seuil.`,
    regles: [`D-105 : deux avertissements, le second explicite ; le joueur est prévenu avant le seuil (D-90).`, `Le compteur est commun aux annonces et aux décisions, et repart de zéro à chaque partie.`],
    roblox: [`Le bouton « Je suis là » ne change rien au compteur : il ferme le message.`] }
});

M.ecran('exclusion', 'D', 'Retrait pour inactivité', {
  scene: function () { return mil({ sombre: .5, joueurs: [ABS(J[0]), J[1], J[2], J[3]] }); },
  ui: function (c) { return `${M.modal(`<div class="sur" style="text-align:center">Trois temps écoulés</div><h4>Partie quittée</h4>
    <p style="text-align:center">La partie continue sans vous.</p>
    <div class="liste-pr"><div><span>Résultat</span><b>défaite</b></div><div><span>Récompense</span><b>aucune</b></div><div><span>Série</span><b>remise à zéro</b></div><div><span>Records</span><b>conservés</b></div></div>
    <div class="acts">${b('Rejoindre une table', 'or', 'E', 'A', 'data-va="decouverte"')}${b('Regarder la fin', '', 'O', 'X', 'data-va="spectateur"')}${b('Comment jouer ?', 'fin', 'H', 'Y', 'data-va="vignettes"')}</div>`)}`; },
  notes: { statut: [OK],
    but: `Troisième temps écoulé : le joueur quitte la partie. Le ton reste factuel.`,
    regles: [`D-105 : retrait au troisième temps écoulé cumulé de la partie.`, `Conséquences : défaite, ni Crédit ni XP, pas de progression de mission, série à zéro, records conservés.`, `Une déconnexion reconnue ne compte pas comme inactivité (D-93).`],
    roblox: [`Le siège est libéré ; le joueur reste libre de se rasseoir à la partie suivante.`] }
});

M.ecran('deconnexion', 'D', 'Un joueur se déconnecte', {
  scene: function () { return mil({ centre: {}, joueurs: [J[0], J[1], ABS(J[2]), J[3]] }); },
  ui: function (c) { return `${M.phase('Marco doit décider', 2, 'En attente de son retour')}${M.scores([1, 1, 1, 0], 1)}
    ${M.plaques({ joueurs: [J[0], J[1], ABS(J[2]), J[3]], roles: { 0: 'annonce', 2: 'absent · 24 s' }, rolesCl: { 2: 'abs' } })}${M.bulle(0, 'Dix !')}
    ${M.msg('Marco est déconnecté : sa place est réservée encore 24 s. Sans retour, la décision passe à Sacha.', 'alerte')}
    ${M.main(MAIN4.slice(1), { passif: 1 })}${M.suite([['Vous restez seul', 'suspension'], ['Aucun décideur', 'neutralisee']])}`; },
  notes: { statut: [OK],
    but: `Une coupure ne doit ni bloquer la table ni punir les présents.`,
    voit: [`Le siège de Marco, marqué absent, avec son délai. Ce qui se passera à la fin du délai.`],
    regles: [`D-93 : siège réservé 30 s au plus, 30 s cumulées par joueur et par partie ; aucun ordinateur ne joue à sa place.`, `D-118 (règle 5) : la décision passe à un autre joueur à la fin du délai de l’absent ; le remplaçant a un délai complet.`, `Les temps écoulés dus à une déconnexion reconnue ne comptent pas comme inactivité.`],
    roblox: [`Les cartes de l’absent restent sur le serveur.`, `Le siège de reconnexion est lié au serveur d’origine (D-117).`] }
});

M.ecran('suspension', 'D', 'Partie suspendue', {
  scene: function () { return mil({ sombre: .45, joueurs: [J[0], ABS(J[1]), ABS(J[2]), ABS(J[3])] }); },
  ui: function (c) { return `${M.plaques({ joueurs: [J[0], ABS(J[1]), ABS(J[2]), ABS(J[3])], roles: { 1: 'absente', 2: 'absent', 3: 'absent' }, rolesCl: { 1: 'abs', 2: 'abs', 3: 'abs' } })}
    <div class="pl deco" style="left:50%;top:50%;transform:translate(-50%,-50%);padding:1.2em 2em;text-align:center;max-width:40em">
      <div class="sur">Vous êtes le seul joueur connecté</div><div class="t-jeu" style="font-size:1.5em">Partie suspendue</div>
      <div class="compte">22</div><div class="mini">secondes avant la reprise ou la clôture</div><div class="lg"></div>
      <div class="petit">Si personne ne revient, la partie se termine. Les points comptés sont ceux de la dernière annonce résolue.</div>
      <div class="mini">Suspension restante pour cette partie : 52 s sur 60.</div>
      <div class="acts" style="display:flex;justify-content:center;margin-top:.8em">${b('Quitter la partie', 'fin', 'Échap', 'B', 'data-va="depart"')}</div>
    </div>`; },
  notes: { statut: [OK],
    but: `Un joueur resté seul attend, sans pouvoir forcer la fin à son avantage.`,
    voit: [`Le délai, ce qui arrivera, le temps de suspension qui reste.`, `Il n’y a pas de bouton « Terminer maintenant ».`],
    regles: [`D-93 : un seul connecté, suspension de 30 s au plus par interruption, 60 s cumulées par partie.`, `D-93 : « Terminer maintenant » est supprimé tant qu’un délai de reconnexion adverse est actif.`, `D-118 (règle 2) : un joueur honnête resté seul avant deux tours complets reçoit une XP de participation au prorata, sans Crédits ni victoire, neutre pour les séries.`],
    roblox: [`Le chronomètre de partie est gelé ; seul le délai de suspension court.`] }
});

M.ecran('reconnexion', 'D', 'Revenir dans sa partie', {
  scene: function () { return mil({ sombre: .45 }); },
  ui: function (c) { return `${M.phase('Lina annonce à Sacha', 2)}${M.scores([1, 1, 1, 0], 1)}${M.plaques({ actif: 1 })}
    ${M.modal(`<div class="sur" style="text-align:center">Reconnexion</div><h4>Vous revoilà</h4>
      <p style="text-align:center">Votre place vous attendait. Reprise au tour 2 : Lina annonce.</p>
      <div class="liste-pr"><div><span>Vos cartes et vos points</span><b class="ok-t">rétablis</b></div><div><span>Absence utilisée</span><b>12 s sur 30</b></div></div>
      <div class="acts">${b('Reprendre', 'or', 'Entrée', 'A', 'data-va="observer"')}</div>`)}
    ${M.main(MAIN4.slice(1), { passif: 1 })}`; },
  notes: { statut: [OK],
    but: `Au retour, le joueur retrouve sa main, ses points et le fil de la partie.`,
    regles: [`D-93 : reconnexion sur le même serveur dans la première version.`, `D-117 : le siège reste lié au serveur d’origine ; les compteurs de protection suivent le joueur.`, `D-97 : les joueurs reconnectés ne reçoivent que leur propre état privé.`],
    roblox: [`À la reconnexion, le serveur renvoie l’état public complet, puis l’état privé du joueur.`, `On attend que le joueur soit chargé avant de l’inscrire à nouveau.`] }
});

M.ecran('neutralisee', 'D', 'Annonce neutralisée', {
  scene: function () { return mil({ joueurs: [J[0], J[1], ABS(J[2]), ABS(J[3])] }); },
  ui: function (c) { return `${M.phase('Annonce neutralisée', 2)}${M.scores([1, 1, 1, 0], 1)}
    ${M.plaques({ joueurs: [J[0], J[1], ABS(J[2]), ABS(J[3])], roles: { 2: 'absent', 3: 'absent' }, rolesCl: { 2: 'abs', 3: 'abs' } })}
    ${M.vic('Cette annonce est neutralisée. Nous passons à la suivante.')}
    ${M.msg('Aucun décideur n’est disponible : aucun point, carte non révélée.')}
    ${M.main(MAIN4.slice(1), { passif: 1 })}`; },
  notes: { statut: [OK, ['idee', 'Un point d’interprétation']],
    but: `Si le remplaçant est lui aussi déconnecté et qu’aucun autre joueur ne peut décider, personne ne décide à sa place.`,
    regles: [`D-118 (exception à la règle 3) : aucune décision automatique « Croire » ou « Défier » ; l’annonce est neutralisée, sans point, sans révélation, sans pénaliser l’auteur.`, `Les règles de suspension et de reconnexion déjà validées passent avant (D-93).`],
    noter: [`Lecture retenue par Claude, à confirmer : à quatre joueurs, on cherche d’abord un autre adversaire connecté et admissible avant de neutraliser.`],
    roblox: [`Message identique pour une vérité et pour un bluff : la neutralisation ne révèle rien.`] }
});

M.ecran('depart', 'D', 'Quitter la partie', {
  scene: function () { return mil({ sombre: .5 }); },
  ui: function (c) { return `${M.modal(`<h4>Quitter la partie ?</h4>
    <p style="text-align:center">Quitter maintenant compte comme une défaite.<br>Les autres joueurs continuent.</p>
    <div class="acts">${b('Rester à la table', 'or', 'Échap', 'B', 'data-va="observer"')}${b(c.man ? 'Quitter (maintenir)' : 'Quitter', 'bord', 'Q', 'Y', 'data-va="decouverte"')}</div>`)}`; },
  notes: { statut: [OK],
    but: `Un départ volontaire est confirmé, jamais accidentel.`,
    regles: [`D-93 : « Quitter » vaut défaite immédiate, après confirmation.`, `D-118 (règle 9) : un « Quitter » confirmé est volontaire ; une perte de connexion non récupérée est une déconnexion.`],
    roblox: [`Le bouton par défaut est « Rester ». À la manette, il faut maintenir le bouton pour quitter.`] }
});

M.ecran('plafond', 'D', 'Plafond horaire', {
  scene: function () { return { joueurs: [J[0], J[1], J[2], VIDE], mains: [0, 0, 0, 0] }; },
  ui: function (c, loc) {
    var p = !loc.avert;
    return `${M.plaques({ joueurs: [J[0], J[1], J[2], VIDE], libres: 1 })}
      <div class="pl deco zb" style="max-width:${c.tel ? 60 : 46}em">
        <div class="sur">Récompenses en Crédits</div>
        <div class="t-jeu" style="font-size:1.3em">${p ? 'En pause · retour dans 14 min' : 'Bientôt en pause'}</div>
        <div class="jauge"><i style="width:${p ? 100 : 86}%"></i></div>
        <div class="petit">${p ? 'Vous avez reçu beaucoup de récompenses cette heure-ci aux tables de bluff. Vous pouvez continuer à jouer : la partie, les points et le classement ne changent pas.' : 'Encore environ 900 Crédits avant la pause horaire. Cette partie est récompensée normalement.'}</div>
        ${p ? '<div class="mini" style="margin-top:.4em">Proposition non validée : l’XP continue à taux réduit, les missions et les compagnons progressent.</div>' : ''}
        <div class="acts">${b(p ? 'Jouer quand même' : 'Je suis prêt', 'or', 'E', 'A', 'data-va="prets"')}${b('En savoir plus', 'fin', 'H', 'Y')}</div>
      </div>
      ${M.suite([[p ? 'Voir l’avertissement discret' : 'Voir la pause', '!bascule']])}`; },
  sur: function (d, loc) { if (d.act === 'bascule') { loc.avert = !loc.avert; M.rafraichir(); } },
  notes: { statut: [['ok', 'Principe validé'], PROV, ['idee', 'Suite : proposition Q-25']],
    but: `Le plafond horaire s’explique avant la partie, sans accuser, et laisse jouer.`,
    voit: [`Le temps avant le retour des récompenses, ce qui continue, un bouton pour jouer quand même.`],
    regles: [`D-104 : plafond de 6 500 Crédits bruts par compte sur 60 minutes glissantes, commun aux tables de bluff (montant provisoire) ; huit exigences pour le joueur.`, `D-110 : franchise de 3 000 Crédits, provisoire.`, `D-89 : l’indication ne change jamais pendant une partie.`, `Ce qui continue après le plafond (XP, missions, compagnons, séries) est la proposition Q-25 de B2, non validée.`],
    roblox: [`Le compteur suit le joueur d’un serveur à l’autre (étude en B3, autorisation séparée).`, `Rien de tout cela n’existe avant B7.`] }
});

/* ============ E. APPRENDRE ============ */
var PHRASES = ['Posez une carte face cachée et annoncez une valeur, vraie ou fausse.', 'Le joueur désigné par Victoria vous croit ou vous défie.', 'Un bluff cru vous rapporte un point secret.', 'Un défi révèle la carte : celui qui avait raison marque un point.', 'Après trois tours, le meilleur total gagne.'];

M.ecran('vignettes', 'E', 'Comment jouer ?', {
  scene: function () { return { mains: [0, 0, 0, 0], sombre: .55 }; },
  ui: function (c) {
    var v = '<div class="vign">';
    PHRASES.forEach(function (p, i) { v += '<div><b>' + (i + 1) + '</b><span>' + p + '</span></div>'; });
    return M.modal(`<div class="sur" style="text-align:center">${M.nomJeu()}</div><h4>Comment jouer ?</h4>${v}</div>
      <p class="mini" style="text-align:center">De 2 à 4 joueurs · chacun pour soi · sans mise · 5 cartes, 3 tours.</p>
      <div class="acts">${b('J’ai compris', 'or', 'Entrée', 'A', 'data-va="attente"')}${b('Tutoriel avec Victoria', '', 'T', 'X', 'data-va="tutoriel"')}${b('Entraînement', 'fin', 'N', 'Y', 'data-va="entrainement"')}</div>`); },
  notes: { statut: [OK],
    but: `Le jeu tient en cinq phrases, lisibles en moins de trente secondes.`,
    regles: [`D-95 : niveau 1, trois à cinq vignettes, depuis le totem, la table et l’interface.`, `D-97 : cinq phrases pour le joueur.`],
    roblox: [`Fenêtre unique, sans défilement sur téléphone.`, `Prévue après le deuxième jalon avec le tutoriel et l’entraînement (D-120).`] }
});

M.ecran('tutoriel', 'E', 'Tutoriel avec Victoria', {
  scene: function () { return { joueurs: [J[0], VIDE, VIDE, VIDE], mains: [0, 0, 0, 0] }; },
  ui: function (c) { return `<div class="ruban passif">Tutoriel · aucune récompense · sans limite de temps</div>
    <div class="pl deco phase passif" style="top:${c.tel ? '3em' : '3.4em'}"><div class="sur">Situation 3 sur 8</div><div class="etape"><i class="f"></i><i class="f"></i><i class="f"></i><i></i><i></i><i></i><i></i><i></i></div></div>
    ${M.plaques({ joueurs: [J[0], VIDE, VIDE, VIDE] })}
    ${M.vic('Posez ce <b>Huit</b> et annoncez « <b>Roi</b> ». C’est un bluff : si je vous crois, vous marquez un point secret.')}
    ${M.main(MAIN5, { sel: 0 })}${M.vals('R')}
    <div class="za">${b('Annoncer', 'or', 'Entrée', 'A', 'data-va="entrainement"')}${b('Passer le tutoriel', 'fin', 'Échap', 'B', 'data-va="decouverte"')}</div>`; },
  notes: { statut: [OK],
    but: `Huit situations jouées avec Victoria, dont le bluff « Huit annoncé Roi ».`,
    regles: [`D-95 : tutoriel 3D lancé depuis le totem, hors siège ; il ne bloque jamais la vraie table ; 1 à 2 minutes, facultatif, sans chronomètre.`, `Aucun Crédit, aucune XP, aucune statistique, aucun effet sur les séries.`, `La valeur guidée n’existe qu’ici : en partie réelle, rien n’est prérempli (D-97).`],
    roblox: [`Décor et cartes du tutoriel créés chez le joueur seulement.`, `Mémorisation : mémoire de session en attendant un stockage (autorisation séparée).`] }
});

M.ecran('entrainement', 'E', 'Entraînement', {
  scene: function () { return { joueurs: [J[0], VIDE, VIDE, VIDE], mains: [0, 0, 0, 0], centre: {} }; },
  ui: function (c) { return `<div class="ruban passif">Entraînement contre Victoria · aucune récompense, aucune statistique</div>
    ${M.plaques({ joueurs: [J[0], VIDE, VIDE, VIDE], libres: 1, roles: { 0: 'annonce' } })}${M.bulle(0, 'As !')}
    ${M.vic('Hmm… je vous crois.')}
    ${M.msg('Un joueur vient de s’asseoir : la vraie partie commence dans 5 s.', 'alerte')}
    ${M.main(MAIN4, { passif: 1 })}
    <div class="za">${b('Quitter la table', 'fin', 'Échap', 'B', 'data-va="decouverte"')}</div>`; },
  notes: { statut: [OK],
    but: `Jouer seul contre Victoria en attendant, sans rien gagner et sans bloquer la table.`,
    regles: [`D-84 : entraînement facultatif, sur un vrai siège ; aucun Crédit, aucune XP, aucune statistique, aucune série.`, `Il n’empêche jamais un vrai joueur de s’asseoir ; une courte transition le termine à l’arrivée d’un deuxième joueur.`, `Aucun ordinateur dans les véritables parties (D-99).`, `Victoria ne reçoit que la vue d’un joueur (D-92).`],
    roblox: [`Victoria décide par des règles simples, sans lire la carte posée.`, `Pas de chronomètre à l’entraînement (D-90).`] }
});

M.ecran('conseils', 'E', 'Conseils des premières parties', {
  scene: function () { return { mains: [0, 5, 5, 5] }; },
  ui: function (c) { return `${M.phase('À vous d’annoncer', 1, 'Lina décidera')}${M.scores([0, 0, 0, 0], 0)}${M.chrono(14, 15, 0)}
    ${M.plaques({ actif: 0, roles: { 0: 'annonce' } })}${M.main(MAIN5, { nav: 1 })}${M.vals(null)}
    <div class="pl toast priv" style="white-space:normal;max-width:${c.tel ? 46 : 38}em;text-align:left">
      <span><span class="sur">Conseil · partie 2 sur 3</span><br>Vous pouvez annoncer n’importe quelle valeur. Un bluff cru rapporte un point secret.</span>
      ${b('Ne plus afficher', 'fin', 'F', 'Y')}</div>
    <div class="za">${b('Annoncer', 'or', 'Entrée', 'A', 'disabled')}</div>`; },
  notes: { statut: [OK],
    but: `Pendant les trois premières vraies parties, un conseil général par moment clé.`,
    regles: [`D-95 : conseils désactivables ; aucun conseil personnalisé, aucune analyse de main, aucune probabilité, aucun indice de bluff.`, `D-96 : aucun conseil ne dépend de la main du joueur.`],
    roblox: [`Texte tiré d’une liste fixe, la même pour tous.`] }
});

M.ecran('spectateur', 'E', 'Observer une partie', {
  scene: function () { return mil({ centre: {}, designe: 3, joueurs: [{ nom: 'Noé', haut: '#8a5a3a', peau: '#d9a27c', chev: '#3a2416' }, J[1], J[2], J[3]], mains: [3, 3, 3, 3] }); },
  ui: function (c) { return `<div class="ruban passif">Vous observez · Table 1</div>
    <div class="pl deco phase passif" style="top:${c.tel ? '3em' : '3.4em'}"><div class="sur">Tour 2 sur 3</div><div class="gros">Marco annonce à Noé</div></div>
    ${M.scores([1, 1, 1, 0], 0, { spect: 1, nom0: 'Noé' })}
    ${M.plaques({ moi: false, joueurs: [{ nom: 'Noé' }, J[1], J[2], J[3]], actif: 0, roles: { 2: 'annonce', 0: 'décide' } })}${M.bulle(2, 'Valet !')}${M.aide(['8', 'D', 'A'])}
    <div class="za">${b('Me prévenir quand une place se libère', 'or', 'E', 'A')}${b('Quitter la vue', 'fin', 'Échap', 'B', 'data-va="decouverte"')}</div>`; },
  notes: { statut: [OK],
    but: `Un spectateur suit la partie sans rien apprendre de plus que les joueurs.`,
    voit: [`Les annonces, les décisions, les points publics, les cartes révélées. Aucune main, aucun point secret.`],
    regles: [`D-89 : les spectateurs ne voient que l’information publique.`, `D-91 : « Observer » et « Me prévenir » sont des actions du totem ; jamais de réservation à distance.`, `D-95 : spectateurs sans siège.`],
    roblox: [`Les spectateurs reçoivent le même état public que la table, rien d’autre.`, `Zone de spectateurs délimitée au sol, hors du passage.`] }
});

/* ============ F. OPTIONS ============ */
M.ecran('joker', 'F', 'Joker de défi (désactivé)', {
  scene: function () { return { joueurs: [J[0], J[1], J[2], VIDE], mains: [0, 3, 3, 0], centre: {}, designe: 2, jouees: [[null], [null], [{ v: '9' }], []] }; },
  ui: function (c, loc) { return `${M.phase('Lina annonce à Marco', 2, 'Partie à trois joueurs')}${M.scores([1, 0, 1, null], 0)}
    ${M.plaques({ joueurs: [J[0], J[1], J[2], VIDE], actif: 2, roles: { 1: 'annonce', 2: 'décide' } })}${M.bulle(1, 'As !')}
    ${M.main(MAIN4, { passif: 1 })}${M.aide(['9'])}
    <div class="za">${loc.actif ? b('Joker de défi · 1 par partie', 'bord', 'J', 'Y') + '<div class="mini passif" style="max-width:20em">Vous défiez hors de votre tour. Une seule fois par partie, jamais en mort subite.</div>' : b('Joker de défi', 'fin', 'J', 'Y', 'disabled') + '<div class="mini passif">Option désactivée par défaut</div>'}</div>
    ${M.suite([[loc.actif ? 'Revenir à l’état par défaut' : 'Aperçu de l’option activée', '!bascule']])}`; },
  sur: function (d, loc) { if (d.act === 'bascule') { loc.actif = !loc.actif; M.rafraichir(); } },
  notes: { statut: [['prov', 'Maquette seulement'], ['ok', 'Désactivé par défaut']],
    but: `Une option étudiée pour les parties à trois : un défi hors tour, une fois par partie.`,
    regles: [`D-114 : « Maquette uniquement à trois joueurs. » « Désactivé par défaut. » « À tester avec de vrais joueurs avant toute activation définitive. »`, `D-119 : le joker reste une maquette désactivée par défaut.`],
    noter: [`Le détail de la résolution (qui marque, que devient la décision du décideur) reste à préciser avant tout essai.`, `Il ne sera pas programmé dans la première table jouable.`] }
});
})();
