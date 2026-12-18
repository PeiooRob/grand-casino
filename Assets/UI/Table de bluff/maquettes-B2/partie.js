/* GRAND CASINO — Table de bluff, maquettes B2. Partie jouable de démonstration.
   Les trois adversaires sont simulés par la maquette, pour faire sentir le rythme et l'interface.
   Dans le jeu, aucun ordinateur ne joue dans les véritables parties (D-84, D-99). */
(function () {
'use strict';
var M = MQ, J = M.J, VAL = M.VAL, NOMV = M.NOMV, b = M.b;
var D = null, tMin = null, tHor = null;

function alea(n) { return Math.floor(Math.random() * n); }
function nom(i, maj) { return i === 0 ? (maj ? 'Vous' : 'vous') : J[i].nom; }
function arreterChrono() { if (tHor) { clearInterval(tHor); tHor = null; } }
function arreter() { arreterChrono(); if (tMin) { clearTimeout(tMin); tMin = null; } }
function apres(ms, fn) { if (tMin) clearTimeout(tMin); tMin = setTimeout(function () { tMin = null; if (D) fn(); }, D.vite ? 4 : ms); }

function nouvelle() {
  arreter();
  var paquet = [];
  VAL.forEach(function (v) { ['♠', '♥', '♦', '♣'].forEach(function (s) { paquet.push({ v: v, s: s }); }); });
  for (var i = paquet.length - 1; i > 0; i--) { var k = alea(i + 1), t = paquet[i]; paquet[i] = paquet[k]; paquet[k] = t; }
  D = { j: [0, 1, 2, 3].map(function () { return { main: paquet.splice(0, 5), pub: 0, sec: 0, dem: 0, exp: 0, jouees: [] }; }),
    tour: 1, premier: alea(4), k: 0, vues: [], prolonge: false, msg: '', prive: '', phase: '', centre: null, ann: null, dec: null,
    sel: null, val: null, t: 0, tt: 0, ms: null, fin: null, vite: M.etat.auto, parties: (D ? D.parties : 0) + 1 };
  annoncer();
}

function annonceur() { return D.ms ? D.ms.f[D.k] : (D.premier + (D.tour - 1) + D.k) % 4; }
function decideur(a) {
  if (D.ms) { var f = D.ms.f; return f[(f.indexOf(a) + 1) % f.length]; }
  return (a + D.tour) % 4; /* tour 1 : le suivant ; tour 2 : en face ; tour 3 : le précédent */
}
function point(i, type) { if (D.ms) D.ms.p[i]++; else D.j[i][type]++; if (type === 'dem' ) return; }

function lancerChrono(s, fn) {
  arreterChrono(); D.t = s; D.tt = s;
  if (D.vite) return;
  tHor = setInterval(function () {
    if (!D) return arreterChrono();
    D.t--;
    if (D.t <= 0) { arreterChrono(); fn(); }
    else { var e = document.getElementById('chr'); if (e) e.outerHTML = chronoHtml(); }
  }, 1000);
}
function chronoHtml() {
  var plus = (D.phase === 'moi-decide' || D.phase === 'moi-annonce') && !D.prolonge ? b('+10 s', 'fin', 'P', 'X', 'data-act="plus"') : '';
  return M.chrono(D.t, D.tt, D.j[0].exp, { plus: plus });
}

function annoncer() {
  var a = annonceur();
  D.ann = a; D.dec = decideur(a); D.centre = null; D.sel = null; D.val = null; D.prive = ''; D.msg = '';
  if (!D.j[a].main.length) return suivant();
  if (a === 0) {
    D.phase = 'moi-annonce'; M.rafraichir();
    lancerChrono(15, function () {
      D.j[0].exp++;
      if (D.j[0].exp >= 3) return exclure();
      D.msg = 'Temps écoulé : votre tour est passé, sans carte ni point.'; D.phase = 'resultat'; M.rafraichir(); apres(2400, suivant);
    });
    if (D.vite) apres(1, function () {
      if (Math.random() < .12) { D.j[0].exp++; if (D.j[0].exp >= 3) return exclure(); return suivant(); }
      var i = alea(D.j[0].main.length); poser(0, i, Math.random() < .5 ? D.j[0].main[i].v : VAL[alea(8)]);
    });
  } else {
    D.phase = 'autre-annonce'; M.rafraichir();
    apres(1500, function () {
      var m = D.j[a].main, i = alea(m.length), v = m[i].v;
      if (Math.random() < .45) { do { v = VAL[alea(8)]; } while (v === m[i].v); }
      poser(a, i, v);
    });
  }
}

function poser(a, i, v) {
  arreterChrono();
  var cd = D.j[a].main.splice(i, 1)[0];
  D.centre = { c: cd, v: v, de: a }; D.sel = null; D.val = null;
  if (D.dec === 0) {
    D.phase = 'moi-decide'; M.rafraichir();
    lancerChrono(10, function () { D.j[0].exp++; if (D.j[0].exp >= 3) return exclure(); resoudre(false, true); });
    if (D.vite) apres(1, function () { resoudre(Math.random() < .5); });
  } else {
    D.phase = 'autre-decide'; M.rafraichir();
    apres(1800, function () { resoudre(Math.random() < .45); });
  }
}

function resoudre(defi, expire) {
  arreterChrono();
  var x = D.centre, a = x.de, d = D.dec, bluff = x.c.v !== x.v;
  D.prive = ''; D.defi = defi;
  if (defi) {
    x.rev = true; D.vues.push(x.c.v); D.j[a].jouees.push({ v: x.c.v, rge: M.rouge(x.c) });
    if (bluff) { point(d, 'pub'); if (!D.ms) D.j[d].dem++; D.msg = 'Annonce « ' + NOMV[x.v] + ' » : c’était ' + NOMV[x.c.v] + '. <b>+1 point pour ' + nom(d) + '.</b>'; }
    else { point(a, 'pub'); D.msg = 'Annonce « ' + NOMV[x.v] + ' » : c’était vrai. <b>+1 point pour ' + nom(a) + '.</b>'; }
  } else {
    D.j[a].jouees.push(null);
    D.msg = (expire ? 'Temps écoulé : votre silence vaut « Je te crois ». ' : nom(d, true) + (d === 0 ? ' croyez' : ' croit') + ' l’annonce. ') + 'La carte reste cachée.';
    if (bluff) { point(a, 'sec'); if (a === 0) D.prive = 'Bluff réussi : <b>+1 point secret</b>'; }
  }
  D.phase = 'resultat'; M.rafraichir();
  apres(defi ? 3200 : 2600, suivant);
}

function suivant() {
  D.centre = null; D.k++;
  var n = D.ms ? D.ms.f.length : 4;
  if (D.k >= n) {
    if (D.ms) return finMortSubite();
    D.k = 0; D.tour++;
    if (D.tour > 3) return fin();
    D.phase = 'tour'; D.msg = 'Tour ' + D.tour + ' : le décideur change. ' + ['', '', 'Le joueur d’en face décide.', 'Le joueur précédent décide.'][D.tour];
    M.rafraichir(); return apres(2400, annoncer);
  }
  annoncer();
}

function fin() {
  var t = D.j.map(function (j, i) { return { i: i, tot: j.pub + j.sec, dem: j.dem }; });
  t.sort(function (x, y) { return y.tot - x.tot || y.dem - x.dem; });
  var top = t.filter(function (x) { return x.tot === t[0].tot && x.dem === t[0].dem; });
  D.rev = true; D.centre = null;
  if (t[0].tot === 0) { D.fin = { nul: true }; D.phase = 'fin'; return M.rafraichir(); }
  if (top.length === 1) { D.fin = { g: [top[0].i] }; D.phase = 'fin'; return M.rafraichir(); }
  D.ms = { f: top.map(function (x) { return x.i; }).sort(), p: [0, 0, 0, 0] }; D.k = 0;
  D.phase = 'ms-intro'; D.msg = 'Égalité au total et aux bluffs démasqués.'; M.rafraichir();
  apres(3200, annoncer);
}
function finMortSubite() {
  var f = D.ms.f, p = D.ms.p, mx = Math.max.apply(null, f.map(function (i) { return p[i]; }));
  var g = f.filter(function (i) { return p[i] === mx; });
  D.fin = { g: g, ms: true, partage: g.length > 1 }; D.phase = 'fin'; D.centre = null; M.rafraichir();
}
function exclure() { arreter(); D.phase = 'exclu'; D.centre = null; M.rafraichir(); }

/* ---------- rendu ---------- */
function scene() {
  if (!D) return {};
  var e = { mains: [0, D.j[1].main.length, D.j[2].main.length, D.j[3].main.length], jouees: D.j.map(function (j) { return j.jouees.slice(-3); }) };
  if (D.centre) e.centre = D.centre.rev ? { v: D.centre.c.v, rge: M.rouge(D.centre.c) } : {};
  if (D.phase === 'moi-decide' || D.phase === 'autre-decide') e.designe = D.dec;
  if (D.ms) { e.halos = D.ms.f; e.dore = 1; }
  if (D.phase === 'fin' || D.phase === 'exclu') e.sombre = .5;
  return e;
}

function ecranFin() {
  var f = D.fin, t, h = '', L = D.j.map(function (j, i) { return { i: i, pub: j.pub, sec: j.sec, tot: j.pub + j.sec, dem: j.dem }; });
  L.sort(function (x, y) { return y.tot - x.tot || y.dem - x.dem; });
  if (f.nul) t = ['Score nul', 'Personne n’a marqué : aucune victoire, aucune récompense de victoire, séries conservées. La prochaine sera la bonne.'];
  else if (f.partage) t = ['Égalité parfaite', f.g.map(function (i) { return nom(i, true); }).join(' et ') + ' partagent une récompense de victoire.'];
  else t = [f.g[0] === 0 ? 'Victoire !' : 'Victoire de ' + nom(f.g[0]), (f.g[0] === 0 ? 'Vous remportez' : nom(f.g[0], true) + ' remporte') + ' la partie' + (f.ms ? ' en mort subite.' : '.')];
  h += '<table class="tabl"><tr><th>Joueur</th><th>Points publics</th><th>Bluffs réussis</th><th>Total</th><th>Bluffs démasqués</th></tr>';
  L.forEach(function (r, n) {
    h += '<tr class="' + (r.i === 0 ? 'moi ' : '') + 'monte" style="animation-delay:' + (n * .45) + 's"><td>' + nom(r.i, true) + '</td><td class="n">' + r.pub + '</td><td class="n">+ ' + r.sec + '</td><td class="n"><b>' + r.tot + '</b></td><td class="n">' + r.dem + '</td></tr>';
  });
  h += '</table>';
  if (f.ms) h += '<p class="mini" style="text-align:center">Mort subite : ' + D.ms.f.map(function (i) { return nom(i, true) + ' ' + D.ms.p[i]; }).join(' · ') + '</p>';
  return M.modal('<div class="sur" style="text-align:center">' + M.nomJeu() + ' · démonstration</div><h4>' + t[0] + '</h4><p style="text-align:center">' + t[1] + '</p>' + h +
    '<div class="acts">' + b('Rejouer', 'or', 'Entrée', 'A', 'data-act="nouvelle"') + '</div>');
}

function ui(c) {
  if (!D) return '';
  var moi = D.j[0], h = '', sousT = '', txt = '', roles = {}, a = D.ann, d = D.dec;
  var bandeau = '<div class="demo passif">Démonstration : les trois adversaires sont simulés par la maquette. Dans le jeu, aucun ordinateur ne joue dans les véritables parties.</div>';
  if (D.phase === 'exclu') return M.modal('<div class="sur" style="text-align:center">Trois temps écoulés</div><h4>Partie quittée</h4><p style="text-align:center">La partie continuerait sans vous : défaite, aucune récompense, série remise à zéro.</p><div class="acts">' + b('Rejouer', 'or', 'Entrée', 'A', 'data-act="nouvelle"') + '</div>') + bandeau;
  if (D.phase === 'fin') return M.plaques({}) + ecranFin() + bandeau;
  if (D.phase !== 'tour' && D.phase !== 'ms-intro') { roles[a] = 'annonce'; if (D.centre) roles[d] = 'décide'; }
  if (D.phase === 'moi-annonce') { txt = 'À vous d’annoncer'; sousT = nom(d, true) + ' décidera'; }
  else if (D.phase === 'autre-annonce') { txt = nom(a, true) + ' choisit sa carte…'; }
  else if (D.phase === 'moi-decide') { txt = 'À vous de décider'; sousT = nom(a, true) + ' annonce : ' + NOMV[D.centre.v]; }
  else if (D.phase === 'autre-decide') { txt = nom(d, true) + ' décide…'; sousT = nom(a, true) + (a === 0 ? ' annoncez : ' : ' annonce : ') + NOMV[D.centre.v]; }
  else if (D.phase === 'tour') txt = 'Fin du tour ' + (D.tour - 1);
  else if (D.phase === 'ms-intro') txt = 'Mort subite';
  else txt = D.defi ? 'Carte révélée' : (D.centre ? 'Annonce crue' : 'Tour passé');
  h += M.phase(txt, D.ms ? 4 : D.tour, sousT);
  if (D.ms) h += '<div class="pl scores passif"><div class="sur">Mort subite</div>' + D.ms.f.map(function (i) { return '<div class="lig' + (i === 0 ? ' moi' : '') + '"><span>' + nom(i, true) + '</span><span class="mini">finaliste</span></div>'; }).join('') + '<div class="mini cache-tel">Compteurs à zéro, révélés à la fin du tour</div></div>';
  else h += M.scores(D.j.map(function (j) { return j.pub; }), moi.sec);
  h += M.plaques({ actif: D.centre ? d : a, roles: roles, eteints: D.ms ? [0, 1, 2, 3].filter(function (i) { return D.ms.f.indexOf(i) < 0; }) : null });
  if (D.centre) h += M.bulle(D.centre.de, NOMV[D.centre.v] + ' !');
  if (D.phase === 'ms-intro') h += M.vic('Mort subite : chacun joue une dernière carte.');
  if (D.phase === 'moi-decide') h += M.vic('À vous : croyez-vous cette annonce ?');
  if (D.phase === 'resultat' && D.centre && D.centre.rev) h += '<div class="reveal passif">' + M.carte(D.centre.c, 'grande fixe') + '</div>';
  if (D.msg && (D.phase === 'resultat' || D.phase === 'tour' || D.phase === 'ms-intro')) h += M.msg(D.msg, /Temps écoulé/.test(D.msg) ? 'alerte' : '');
  if (D.prive) h += M.prive(D.prive);
  h += M.aide(D.vues);
  if (D.phase === 'moi-annonce') {
    var cd = D.sel !== null ? moi.main[D.sel] : null, ok = cd && D.val;
    h += chronoHtml() + M.main(moi.main, { sel: D.sel, nav: 1 }) + M.vals(D.val);
    h += ok ? M.prive('Votre carte : <b>' + NOMV[cd.v] + '</b> · vous annoncez : <b>' + NOMV[D.val] + '</b> — ' + (cd.v === D.val ? 'c’est la vérité' : 'c’est un bluff'))
      : '<div class="pl toast priv passif">' + (cd ? 'Choisissez la valeur à annoncer, vraie ou fausse' : 'Choisissez d’abord une carte de votre main') + '</div>';
    h += '<div class="za">' + b('Annoncer', 'or', 'Entrée', 'A', (ok ? '' : 'disabled ') + 'data-act="annoncer"') + '</div>';
  } else {
    h += M.main(moi.main, { passif: 1 });
    if (D.phase === 'moi-decide') h += chronoHtml() + '<div class="zd">' + b('Je te crois', 'or', 'C', 'A', 'data-act="croire"') + b('Tu bluffes !', 'bord', 'B', 'X', 'data-act="defier"') + '</div>';
    else if (moi.exp) h += '<div class="pl chrono passif" style="' + (c.tel ? 'left:.5em;top:.5em' : 'left:1em;top:1em') + '"><div><div class="mini">Temps écoulés</div><div class="exp">' + [0, 1, 2].map(function (i) { return '<i class="' + (i < moi.exp ? 'pris' : (i === moi.exp && moi.exp === 2 ? 'dernier' : '')) + '"></i>'; }).join('') + '</div></div></div>';
  }
  return h + bandeau;
}

M.ecran('partie-libre', 'F', 'Partie jouable (démonstration)', {
  scene: scene, ui: ui,
  entrer: function () { nouvelle(); },
  quitter: function () { arreter(); D = null; },
  sur: function (ds) {
    if (!D) return;
    if (ds.act === 'nouvelle') return nouvelle();
    if (ds.act === 'plus' && !D.prolonge) { D.prolonge = true; D.t += 10; D.tt += 10; var e = document.getElementById('chr'); if (e) e.outerHTML = chronoHtml(); return; }
    if (D.phase === 'moi-annonce') {
      if (ds.carte !== undefined) { D.sel = +ds.carte; return M.rafraichir(); }
      if (ds.val) { D.val = ds.val; return M.rafraichir(); }
      if (ds.act === 'annoncer' && D.sel !== null && D.val) return poser(0, D.sel, D.val);
    }
    if (D.phase === 'moi-decide') {
      if (ds.act === 'croire') return resoudre(false);
      if (ds.act === 'defier') return resoudre(true);
    }
  },
  notes: { statut: [['ok', 'Règles validées'], ['prov', 'Délais provisoires'], ['idee', 'Adversaires simulés']],
    but: `Une partie complète à quatre, avec les vraies règles : rotation du décideur, points secrets, révélation finale, mort subite, temps écoulés.`,
    voit: [`Laissez passer le temps pour voir les avertissements d’inactivité (trois temps écoulés retirent le joueur).`, `Le bouton « +10 s » ne sert qu’une fois par partie.`],
    regles: [`D-97 : règles du jeu et décideur tournant.`, `D-87 et D-108 : départage par le total, puis les bluffs démasqués, puis la mort subite, puis le partage.`, `D-105 : 15 s pour annoncer, 10 s pour décider, trois temps écoulés.`],
    noter: [`Les trois adversaires sont simulés par la maquette, au hasard : ils n’ont aucune stratégie et ne représentent pas de vrais joueurs.`, `Dans le jeu, aucun ordinateur ne joue dans les véritables parties (D-84, D-99).`, `Aucune récompense n’est affichée ici : les montants restent à fixer en B7.`] }
});

window.PARTIE = { etat: function () { return D; } };
MQ.demarrer();
})();
