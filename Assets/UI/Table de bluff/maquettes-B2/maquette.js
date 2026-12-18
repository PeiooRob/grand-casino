/* GRAND CASINO — Table de bluff, maquettes B2. Application : appareils, navigation, composants d'interface.
   Les écrans sont dans ecrans.js, la partie jouable dans partie.js. */
(function () {
'use strict';
var S = GC.SIEGES, J = GC.JOUEURS;
var VAL = ['7', '8', '9', '10', 'V', 'D', 'R', 'A'];
var NOMV = { '7': 'Sept', '8': 'Huit', '9': 'Neuf', '10': 'Dix', V: 'Valet', D: 'Dame', R: 'Roi', A: 'As' };
var NOMS = ['Sur Parole', 'Le Grand Bluff', 'Double Jeu', 'Parole d’or', 'Vrai ou Bluff', 'Bluff Royal'];
var GROUPES = { A: 'Arriver', B: 'Jouer', C: 'Conclure', D: 'Incidents', E: 'Apprendre', F: 'Options' };
var E = [], idx = {};
var etat = { ecran: 'decouverte', app: 'pc', nom: 0, plein: false, nu: false, auto: false };
var c = {}, loc = {};
var svg, ui, cadre, wrap, elNotes;

function ecran(id, groupe, titre, def) { def.id = id; def.groupe = groupe; def.titre = titre; idx[id] = E.length; E.push(def); }
function nomJeu() { return NOMS[etat.nom] || NOMS[0]; }

/* ---------- composants ---------- */
function at(x, y) {
  var p = GC.pos(x, y, c.app);
  return 'left:' + Math.max(7, Math.min(93, p.l)).toFixed(2) + '%;top:' + p.t.toFixed(2) + '%';
}
function gl(k, m) {
  if (c.man && m) { var cl = { A: 'ga', B: 'gb', X: 'gx', Y: 'gy' }[m]; return '<span class="gl ' + (cl ? 'r ' + cl : '') + '">' + m + '</span>'; }
  if (c.pc && k) return '<span class="gl">' + k + '</span>';
  return '';
}
function b(txt, cls, k, m, attr) { return '<button class="b ' + (cls || '') + (c.man && /(^| )or( |$)/.test(cls || '') ? ' focus' : '') + '" ' + (attr || '') + '>' + txt + gl(k, m) + '</button>'; }
var OEIL = '<svg class="oeil" viewBox="0 0 24 24"><path d="M2 12s4-7 10-7 10 7 10 7-4 7-10 7S2 12 2 12z" fill="none" stroke="currentColor" stroke-width="2"/><circle cx="12" cy="12" r="3" fill="currentColor"/></svg>';

function plaques(o) {
  o = o || {};
  var js = o.joueurs || J, h = '', i;
  for (i = 0; i < 4; i++) {
    var j = js[i], g = S[i], py = g.dos ? (c.tel ? 640 : 700) : g.py, px = g.dos ? (i === 0 ? (c.tel ? 268 : 292) : (c.tel ? 1332 : 1308)) : g.px;
    if (!j || j.vide) { if (o.libres) h += '<div class="pl plaque-nom passif" style="' + at(px, py) + ';opacity:.85"><span class="mini">Place libre</span></div>'; continue; }
    var moi = i === 0 && o.moi !== false; var cl = 'pl plaque-nom passif' + (moi ? ' moi' : '') + (o.actif === i ? ' actif' : '') + (j.absent ? ' absent' : '') + (o.eteints && o.eteints.indexOf(i) >= 0 ? ' eteint' : '');
    var role = '';
    if (o.roles && o.roles[i]) role = '<span class="role' + (o.rolesCl && o.rolesCl[i] ? ' ' + o.rolesCl[i] : '') + '">' + o.roles[i] + '</span>';
    h += '<div class="' + cl + '" style="' + at(px, py) + '">' + (moi ? 'Vous' : j.nom) + role + '</div>';
  }
  if (!o.sansVic) h += '<div class="pl plaque-nom passif" style="' + at(800, 437) + ';font-size:.86em"><span style="color:var(--or)">' + (o.maitre || 'Victoria') + '</span><span class="mini">' + (o.titre || 'Maîtresse de jeu') + '</span></div>';
  return h;
}
function bulle(i, txt) {
  var g = S[i];
  return '<div class="bulle monte passif" style="' + (g.dos ? at(g.ax, g.ay - 128) : at(g.px, g.py - 30)) + '">' + txt + '</div>';
}
function vic(txt) { return '<div class="bulle vic cote monte passif" style="' + at(886, 268) + '">' + txt + '</div>'; }
function phase(txt, tour, sous) {
  var t = '', sur = nomJeu();
  if (tour) {
    t = '<span class="tours">';
    for (var i = 1; i <= 3; i++) t += '<i class="' + (i < tour ? 'fait' : i === tour ? 'cours' : '') + '"></i>';
    t += '</span>';
    sur = tour > 3 ? 'Mort subite' : 'Tour ' + tour + ' sur 3';
  }
  return '<div class="pl deco phase passif"><div class="sur">' + sur + t + '</div><div class="gros">' + txt + '</div>' + (sous ? '<div class="mini">' + sous + '</div>' : '') + '</div>';
}
function scores(pub, sec, o) {
  o = o || {};
  var h = '<div class="pl scores passif"><div class="sur">' + (o.titre || 'Points') + '</div>', k;
  for (var i = 0; i < 4; i++) {
    if (pub[i] === null || pub[i] === undefined) continue;
    var d = '';
    for (k = 0; k < pub[i]; k++) d += '<i></i>';
    if (i === 0 && !o.spect) {
      for (k = 0; k < sec; k++) d += '<i class="s"></i>';
      h += '<div class="lig moi"><span>Vous</span><span class="pts">' + d + '<b>' + pub[i] + '</b>' + (o.sansSecret ? '' : '<span class="mini">+ ' + sec + '</span>') + '</span></div>';
    } else h += '<div class="lig"><span>' + (i === 0 ? o.nom0 : J[i].nom) + '</span><span class="pts">' + d + '<b>' + pub[i] + '</b>' + (o.sansSecret ? '' : '<span class="mini">+ ?</span>') + '</span></div>';
  }
  if (!o.sansSecret) h += '<div class="lg cache-tel"></div><div class="mini cache-tel"><span class="pts"><i></i></span> public &nbsp;·&nbsp; <span class="pts"><i class="s"></i></span> secret, connu de vous seul</div>';
  return h + '</div>';
}
function rouge(cd) { return cd.s === '♥' || cd.s === '♦'; }
function carte(cd, cl, attr) {
  return '<div class="c ' + (rouge(cd) ? 'rge ' : '') + (cl || '') + '" ' + (attr || '') + '><div class="i">' + cd.v + '<small>' + cd.s + '</small></div><div class="v">' + cd.v + '</div><div class="n">' + NOMV[cd.v] + '</div></div>';
}
function dos(cl, attr) { return '<div class="c dos fixe ' + (cl || '') + '" ' + (attr || '') + '><div class="mono"><span>GC</span></div></div>'; }
function main(cartes, o) {
  o = o || {};
  var h = '<div class="main' + (o.passif ? ' passif' : '') + '">';
  if (o.nav) h += '<span class="navg">' + gl('←', '◄') + '</span>';
  cartes.forEach(function (cd, i) { h += carte(cd, (o.sel === i ? 'sel ' : '') + (o.passif ? 'fixe ' : '') + (o.cl || ''), 'data-carte="' + i + '"' + (o.attr ? ' ' + o.attr(i) : '')); });
  if (o.nav) h += '<span class="navg">' + gl('→', '►') + '</span>';
  return h + '</div>';
}
function vals(sel) {
  var h = '<div class="pl vals"><span class="sur">J’annonce</span>' + (c.man ? gl(null, 'LB') : '');
  VAL.forEach(function (v) { h += '<button class="val' + (v === sel ? ' on' : '') + '" data-val="' + v + '" title="' + NOMV[v] + '">' + v + '</button>'; });
  return h + (c.man ? gl(null, 'RB') : '') + '</div>';
}
function anneau(s, tot) { return '<div class="anneau' + (s <= 5 ? ' alerte' : '') + '" style="--p:' + Math.max(0, Math.round(s / tot * 100)) + '%"><span>' + s + '</span></div>'; }
function chrono(s, tot, exp, o) {
  o = o || {};
  var e = '';
  if (exp !== undefined && exp !== null) {
    e = '<div><div class="mini">Temps écoulés</div><div class="exp">';
    for (var i = 0; i < 3; i++) e += '<i class="' + (i < exp ? 'pris' : (i === exp && exp === 2 ? 'dernier' : '')) + '"></i>';
    e += '</div></div>';
  }
  return '<div class="pl chrono" id="chr" style="' + (o.style || (c.tel ? 'left:.5em;top:.5em' : 'left:1em;top:1em')) + '">' + anneau(s, tot) + e + (o.plus || '') + '</div>';
}
function msg(txt, cls) { return '<div class="pl toast monte passif ' + (cls || '') + '" style="top:' + (c.tel ? '13.4em' : '6.6em') + '">' + txt + '</div>'; }
function prive(txt) { return '<div class="pl toast prive priv monte passif">' + OEIL + '<span>' + txt + ' <span class="mini">— vous seul le voyez</span></span></div>'; }
function aide(vues) {
  var h = '<div class="pl aide passif"><div class="sur">Cartes révélées</div>';
  if (!vues || !vues.length) h += '<div class="mini">Aucune pour l’instant</div>';
  else { h += '<div class="rev">'; vues.forEach(function (v) { h += '<span>' + v + '</span>'; }); h += '</div>'; }
  return h + '</div>';
}
function rend(pct, txt) {
  return '<div class="pl rend passif"><div class="sur">Récompenses en Crédits</div><div><b>' + pct + ' %</b> pour cette partie</div><div class="jauge"><i style="width:' + pct + '%"></i></div>' + (txt ? '<div class="mini">' + txt + '</div>' : '') + '</div>';
}
function suite(liens) {
  var h = '<div class="zg"><div class="mini passif">Maquette — voir la suite :</div>';
  liens.forEach(function (l) { h += '<button class="b fin" ' + (l[1].charAt(0) === '!' ? 'data-act="' + l[1].slice(1) + '"' : 'data-va="' + l[1] + '"') + '>' + l[0] + ' →</button>'; });
  return h + '</div>';
}
function modal(html, cl) { return '<div class="modal"><div class="pl deco feuille monte ' + (cl || '') + '">' + html + '</div></div>'; }

/* ---------- rendu ---------- */
function ctx() {
  var a = etat.app;
  c = { app: a, pc: a === 'pc', tel: a === 'tel', tab: a === 'tab', man: a === 'man', tactile: a === 'tel' || a === 'tab', auto: etat.auto };
}
function taille() {
  var v = GC.VB[etat.app], ratio = v[2] / v[3];
  var marge = etat.plein ? 0 : (etat.app === 'tel' ? 48 : etat.app === 'tab' ? 56 : 28);
  var W = wrap.clientWidth - marge, H = wrap.clientHeight - marge;
  var w = Math.min(W, H * ratio), h = w / ratio;
  cadre.style.width = Math.floor(w) + 'px'; cadre.style.height = Math.floor(h) + 'px';
  cadre.className = etat.app === 'tel' ? 'tel' : etat.app === 'tab' ? 'tab' : '';
  cadre.style.setProperty('--u', (h / (etat.app === 'tel' ? 39 : etat.app === 'tab' ? 58 : 72)) + 'px');
}
function rendreNotes(d) {
  var n = d.notes || {}, h = '<h2>' + d.titre + '</h2>';
  if (n.statut) n.statut.forEach(function (s) { h += '<span class="etiq ' + s[0] + '">' + s[1] + '</span>'; });
  if (n.but) h += '<p>' + n.but + '</p>';
  [['voit', 'Ce que voit le joueur'], ['regles', 'Règles appliquées'], ['roblox', 'Réalisation dans Roblox Studio'], ['noter', 'À noter']].forEach(function (p) {
    if (n[p[0]] && n[p[0]].length) { h += '<h3>' + p[1] + '</h3><ul>'; n[p[0]].forEach(function (x) { h += '<li>' + x + '</li>'; }); h += '</ul>'; }
  });
  var cmd = n.cmd && (n.cmd[c.app] || (c.tab && n.cmd.tel));
  if (cmd) h += '<h3>Commandes — ' + { pc: 'ordinateur', tel: 'téléphone', tab: 'tablette', man: 'manette' }[c.app] + '</h3><p>' + cmd + '</p>';
  elNotes.innerHTML = h;
}
function rendre() {
  document.body.classList.toggle('plein', etat.plein); document.body.classList.toggle('nu', etat.nu);
  ctx(); taille();
  var d = E[idx[etat.ecran]] || E[0];
  GC.dessiner(svg, typeof d.scene === 'function' ? d.scene(c, loc) : (d.scene || {}), c.app);
  ui.innerHTML = d.ui ? d.ui(c, loc) : '';
  rendreNotes(d);
  document.querySelectorAll('#liste button').forEach(function (x) { x.classList.toggle('on', x.dataset.ecran === d.id); });
  document.querySelectorAll('#segApp button').forEach(function (x) { x.classList.toggle('on', x.dataset.app === etat.app); });
  var hsh = 'ecran=' + d.id + '&app=' + etat.app + (etat.nom ? '&nom=' + etat.nom : '') + (etat.plein ? '&plein=1' : '') + (etat.nu ? '&nu=1' : '') + (etat.auto ? '&auto=1' : '');
  if (location.hash.slice(1) !== hsh) { try { history.replaceState(null, '', '#' + hsh); } catch (x) { /* certaines pages locales refusent : sans gravité */ } }
}
function aller(id) {
  var av = E[idx[etat.ecran]];
  if (av && av.quitter) av.quitter();
  if (idx[id] === undefined) return;
  etat.ecran = id; loc = {};
  rendre();
  var d = E[idx[id]];
  if (d.entrer) d.entrer(c, loc);
  var bt = document.querySelector('#liste button.on'); if (bt && bt.scrollIntoView) bt.scrollIntoView({ block: 'nearest' });
}
function rafraichir() { rendre(); }
function voisin(p) { var i = idx[etat.ecran] + p; if (i < 0) i = E.length - 1; if (i >= E.length) i = 0; aller(E[i].id); }

function lireHash() {
  location.hash.slice(1).split('&').forEach(function (kv) {
    var p = kv.split('=');
    if (p[0] === 'ecran' && idx[p[1]] !== undefined) etat.ecran = p[1];
    if (p[0] === 'app' && GC.VB[p[1]]) etat.app = p[1];
    if (p[0] === 'nom') etat.nom = Math.max(0, Math.min(NOMS.length - 1, parseInt(p[1], 10) || 0));
    if (p[0] === 'plein') etat.plein = p[1] === '1';
    if (p[0] === 'nu') etat.nu = p[1] === '1';
    if (p[0] === 'auto') etat.auto = p[1] === '1';
  });
}

function demarrer() {
  svg = document.getElementById('scene'); ui = document.getElementById('ui'); cadre = document.getElementById('cadre');
  wrap = document.getElementById('scenewrap'); elNotes = document.getElementById('notes');
  var liste = document.getElementById('liste'), g = '', n = 0, h = '';
  E.forEach(function (d) {
    if (d.groupe !== g) { g = d.groupe; h += '<li><h2>' + GROUPES[g] + '</h2></li>'; }
    n++; h += '<li><button data-ecran="' + d.id + '"><span class="num">' + n + '</span>' + d.titre + '</button></li>';
  });
  liste.innerHTML = h;
  liste.addEventListener('click', function (ev) { var x = ev.target.closest('button'); if (x) aller(x.dataset.ecran); });
  document.getElementById('segApp').addEventListener('click', function (ev) { var x = ev.target.closest('button'); if (x) { etat.app = x.dataset.app; rendre(); } });
  var sel = document.getElementById('selNom');
  NOMS.forEach(function (nm, i) { var o = document.createElement('option'); o.value = i; o.textContent = nm; sel.appendChild(o); });
  lireHash();
  sel.value = etat.nom;
  sel.addEventListener('change', function () { etat.nom = parseInt(sel.value, 10); rendre(); });
  document.getElementById('plein').addEventListener('click', function () { etat.plein = !etat.plein; rendre(); });
  document.getElementById('prec').addEventListener('click', function () { voisin(-1); });
  document.getElementById('suiv').addEventListener('click', function () { voisin(1); });
  document.addEventListener('keydown', function (ev) {
    if (ev.target && /SELECT|INPUT|TEXTAREA/.test(ev.target.tagName)) return;
    if (ev.key === 'ArrowRight') voisin(1);
    if (ev.key === 'ArrowLeft') voisin(-1);
    if (ev.key === 'Escape' && etat.plein) { etat.plein = false; etat.nu = false; rendre(); }
  });
  ui.addEventListener('click', function (ev) {
    var el = ev.target.closest('[data-va],[data-carte],[data-val],[data-act]');
    if (!el || el.disabled) return;
    if (el.dataset.va) return aller(el.dataset.va);
    var d = E[idx[etat.ecran]];
    if (d.sur) d.sur(el.dataset, loc, c);
  });
  window.addEventListener('resize', rendre);
  window.addEventListener('error', function (ev) { var p = document.getElementById('pied'); if (p) p.textContent = 'Erreur de la maquette : ' + ev.message; document.body.setAttribute('data-erreur', ev.message); });
  aller(etat.ecran);
}

window.MQ = { S: S, J: J, VAL: VAL, NOMV: NOMV, NOMS: NOMS, OEIL: OEIL, etat: etat, ecran: ecran, nomJeu: nomJeu, at: at, gl: gl, b: b, plaques: plaques, bulle: bulle, vic: vic,
  phase: phase, scores: scores, carte: carte, dos: dos, main: main, vals: vals, anneau: anneau, chrono: chrono, msg: msg, prive: prive, aide: aide, rend: rend, suite: suite, modal: modal,
  rouge: rouge, aller: aller, rafraichir: rafraichir, demarrer: demarrer, ctx: function () { return c; } };
})();
