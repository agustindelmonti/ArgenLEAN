/* ArgenLEAN · Modo estudiante
 * Muestra, al lado de cada artículo, su formalización en Lean y los teoremas que
 * la usan, con explicación en castellano.
 *
 * Uso: cualquier elemento con data-lean-for="<id de constitucion.json>" ("30",
 * "14bis", "T6", "Preambulo") se llena solo. También se puede llamar a mano:
 *   ArgenEstudiante.render("30", elemento)  → Promise<boolean>
 * Datos: lean.json (generado por tools/lean_index.py), junto a esta página.
 */
(function () {
  "use strict";
  var SRC = (document.currentScript && document.currentScript.dataset.src) || "lean.json";
  var datos = null;
  function cargar() {
    if (!datos) datos = fetch(SRC).then(function (r) {
      if (!r.ok) throw new Error("lean.json " + r.status);
      return r.json();
    });
    return datos;
  }

  var CSS = [
    ".le{margin:14px 0;border:1px solid var(--line,#e4e1da);border-radius:10px;background:var(--card,#fff);font-size:.95rem}",
    ".le>summary{cursor:pointer;padding:10px 14px;list-style:none;display:flex;gap:10px;align-items:center;flex-wrap:wrap}",
    ".le>summary::-webkit-details-marker{display:none}",
    ".le>summary::before{content:'▸';color:var(--lean,#1f7a4d);transition:transform .15s}.le[open]>summary::before{transform:rotate(90deg)}",
    ".le-h{font-weight:700;color:var(--lean,#1f7a4d)}.le-n{color:var(--mut,#6b6b70);font-size:.88rem}",
    ".le-body{padding:0 14px 12px}",
    ".le-mod{border-left:3px solid var(--lean,#1f7a4d);background:var(--soft,#f1eee7);border-radius:6px;padding:10px 12px;margin:8px 0 12px}",
    ".le-mod h5{margin:0 0 4px;font-size:.98rem}.le-mod p{margin:.3em 0;max-width:none}",
    ".le-t{border-top:1px solid var(--line,#e4e1da);padding:10px 0}.le-t:first-of-type{border-top:0}",
    ".le-x{margin:0 0 6px;max-width:none;font-size:1rem;line-height:1.5}",
    ".le-tags{display:flex;gap:6px;flex-wrap:wrap;align-items:center;font-size:.78rem;color:var(--mut,#6b6b70)}",
    ".le-tag{border:1px solid currentColor;border-radius:999px;padding:0 7px;font-weight:600;white-space:nowrap}",
    ".le-tag.g{color:var(--lean,#1f7a4d)}.le-tag.c{color:var(--acc,#2b6cb0)}.le-tag.r{color:var(--read,#9a6b00)}",
    ".le-tags code{font-size:.85em}",
    ".le details{margin-top:6px}.le details>summary{cursor:pointer;color:var(--acc,#2b6cb0);font-size:.86rem}",
    ".le pre{background:var(--soft,#f1eee7);padding:10px 12px;border-radius:8px;overflow:auto;font-size:.82rem;line-height:1.45;margin:6px 0;white-space:pre}",
    ".le .k{color:#a0428a}.le .s{color:var(--lean,#1f7a4d)}.le .c{color:var(--mut,#6b6b70);font-style:italic}.le .n{color:#b5651d}",
    "@media (prefers-color-scheme:dark){.le .k{color:#d38ad0}.le .n{color:#e3a35c}}",
    ".le-p{font-size:.88rem;color:var(--mut,#6b6b70);margin:4px 0;max-width:none}",
    ".le a{color:var(--acc,#2b6cb0)}",
    ".le-glos dl{display:grid;grid-template-columns:max-content 1fr;gap:4px 12px;margin:6px 0;font-size:.88rem}.le-glos dt{font-family:ui-monospace,Menlo,monospace;font-weight:700}.le-glos dd{margin:0}"
  ].join("\n");
  function estilos() {
    if (document.getElementById("estudiante-css")) return;
    var s = document.createElement("style");
    s.id = "estudiante-css";
    s.textContent = CSS;
    document.head.appendChild(s);
  }

  function esc(t) {
    return String(t == null ? "" : t).replace(/[&<>"]/g, function (c) {
      return { "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;" }[c];
    });
  }
  // Markdown mínimo de los docstrings: **negrita**, *cursiva*, `código`.
  function md(t) {
    return esc(t)
      .replace(/`([^`]+)`/g, "<code>$1</code>")
      .replace(/\*\*([^*]+)\*\*/g, "<b>$1</b>")
      .replace(/\*([^*]+)\*/g, "<i>$1</i>")
      .replace(/\n\n+/g, "</p><p>");
  }
  // Resaltado de Lean, suficiente para leer: comentarios, cadenas, palabras clave, números.
  var KW = /\b(theorem|cite|absent|says|lacks|def|inductive|structure|where|match|with|fun|if|then|else|by|decide|omega|simp|cases|induction|refine|exact|at|deriving|namespace|end|open|import|let|true|false)\b/g;
  function hl(src) {
    var out = "", re = /(--[^\n]*|\/-[\s\S]*?-\/)|("(?:[^"\\]|\\.)*")|([^"-]+|-|")/g, m;
    while ((m = re.exec(src))) {
      if (m[1]) out += '<span class="c">' + esc(m[1]) + "</span>";
      else if (m[2]) out += '<span class="s">' + esc(m[2]) + "</span>";
      else out += esc(m[3]).replace(KW, '<span class="k">$1</span>').replace(/\b(\d+)\b/g, '<span class="n">$1</span>');
    }
    return out;
  }

  var TIPO = { cite: ["cita textual", "c"], absent: ["ausencia verificada", "c"] };
  function tags(t) {
    var h = "";
    if (TIPO[t.tipo]) h += '<span class="le-tag ' + TIPO[t.tipo][1] + '">' + TIPO[t.tipo][0] + "</span>";
    else if (t.modelo) h += '<span class="le-tag r">modelo</span>';
    else h += '<span class="le-tag c">sobre el texto</span>';
    h += t.alcance === "general"
      ? '<span class="le-tag g" title="El teorema tiene variables: vale para cualquier valor, no solo un ejemplo.">vale para todos los casos</span>'
      : '<span class="le-tag" title="Afirmación sobre números o textos concretos, verificada por cálculo.">cuenta concreta</span>';
    h += '<code>' + esc(t.corto) + "</code>";
    return h;
  }

  function teorema(t, d) {
    return '<div class="le-t" id="lean-' + esc(t.nombre) + '">' +
      '<p class="le-x">' + md(t.explicacion || t.doc || t.enunciado) + "</p>" +
      '<div class="le-tags">' + tags(t) + "</div>" +
      "<details><summary>Ver en Lean y cómo se prueba</summary>" +
      "<pre>" + hl(t.lean) + "</pre>" +
      '<p class="le-p"><b>Cómo se prueba.</b> ' + esc(t.prueba) + "</p>" +
      '<p class="le-p"><a href="' + esc(t.url) + '" target="_blank" rel="noopener">' + esc(t.archivo) + ":" + t.linea + "</a> · <code>" + esc(t.nombre) + "</code></p>" +
      "</details></div>";
  }

  function modelo(k, m) {
    var defs = (m.definiciones || []).map(function (x) {
      return (x.doc ? "/-- " + x.doc + " -/\n" : "") + x.lean;
    }).join("\n\n");
    var intro = (m.intro || "").split(/\n\n/)[0];
    return '<div class="le-mod"><h5>Modelo: ' + esc(m.titulo || k) + "</h5>" +
      "<p>" + md(intro) + "</p>" +
      '<p class="le-p">' +
      (m.simulador ? '<a href="simuladores.html#' + esc(m.simulador) + '">Probalo en el simulador</a> · ' : "") +
      '<a href="' + esc(m.url) + '" target="_blank" rel="noopener">' + esc(m.archivo) + "</a></p>" +
      (defs ? "<details><summary>Definiciones del modelo</summary><pre>" + hl(defs) + "</pre></details>" : "") +
      "</div>";
  }

  function glosario() {
    return '<details class="le-glos"><summary>¿Cómo se lee Lean?</summary><dl>' +
      "<dt>theorem</dt><dd>Una afirmación con su prueba. Si la prueba está mal, el proyecto no compila.</dd>" +
      "<dt>cite a30 says \"…\"</dt><dd>Teorema: el art. 30 contiene esa frase exacta, byte por byte.</dd>" +
      "<dt>absent a30 lacks \"…\"</dt><dd>Teorema: esa frase no aparece en el art. 30.</dd>" +
      "<dt>def</dt><dd>Una definición: una regla escrita como función (por ejemplo, cuántos votos son dos tercios).</dd>" +
      "<dt>∧ ∨ ¬</dt><dd>«y», «o», «no».</dd><dt>↔</dt><dd>«si y solo si»: las dos cosas son equivalentes.</dd>" +
      "<dt>∀ ∃</dt><dd>«para todo», «existe».</dd><dt>(v : Nat)</dt><dd>Una variable que puede ser cualquier número natural.</dd>" +
      "<dt>a / b</dt><dd>División entera (sin decimales).</dd>" +
      "<dt>decide</dt><dd>Lean calcula y comprueba. Con +kernel lo hace el núcleo de Lean, la parte mínima en la que hay que confiar.</dd>" +
      "<dt>omega</dt><dd>Resuelve aritmética con sumas y comparaciones para todos los números a la vez.</dd>" +
      "</dl></details>";
  }

  function html(id, d) {
    var ns = d.articulos[id] || [], ms = d.articulo_modelos[id] || [];
    if (!ns.length && !ms.length) return null;
    var ts = ns.map(function (n) { return d.teoremas[n]; });
    // modelos primero, después hallazgos sobre el texto
    ts.sort(function (a, b) { return (a.modelo ? 0 : 1) - (b.modelo ? 0 : 1); });
    var n = ts.length;
    return '<details class="le"' + (ArgenEstudiante.abierto ? " open" : "") + "><summary>" +
      '<span class="le-h">Modo estudiante</span>' +
      '<span class="le-n">' + n + (n === 1 ? " teorema verificado" : " teoremas verificados") + " en Lean" +
      (ms.length ? " · " + ms.length + (ms.length === 1 ? " modelo" : " modelos") : "") + "</span></summary>" +
      '<div class="le-body">' +
      ms.map(function (k) { return modelo(k, d.modelos[k]); }).join("") +
      ts.map(function (t) { return teorema(t, d); }).join("") +
      glosario() + "</div></details>";
  }

  function render(id, el) {
    estilos();
    return cargar().then(function (d) {
      var h = html(String(id), d);
      el.dataset.leanDone = "1";
      if (!h) { el.hidden = true; el.innerHTML = ""; return false; }
      el.hidden = false;
      el.innerHTML = h;
      return true;
    }).catch(function (e) {
      el.dataset.leanDone = "1";
      el.hidden = true;
      if (window.console) console.warn("[estudiante]", e);
      return false;
    });
  }

  function barrer(root) {
    var els = (root || document).querySelectorAll("[data-lean-for]:not([data-lean-done])");
    for (var i = 0; i < els.length; i++) render(els[i].getAttribute("data-lean-for"), els[i]);
  }

  var ArgenEstudiante = window.ArgenEstudiante = {
    render: render, cargar: cargar, html: html, glosario: glosario, teorema: teorema, md: md, esc: esc,
    abierto: false
  };

  function iniciar() {
    barrer(document);
    if (window.MutationObserver) {
      new MutationObserver(function (muts) {
        for (var i = 0; i < muts.length; i++) {
          var m = muts[i];
          if (m.type === "attributes") { delete m.target.dataset.leanDone; render(m.target.getAttribute("data-lean-for"), m.target); }
          else if (m.addedNodes.length) { barrer(document); break; }
        }
      }).observe(document.body, { childList: true, subtree: true, attributes: true, attributeFilter: ["data-lean-for"] });
    }
  }
  if (document.readyState === "loading") document.addEventListener("DOMContentLoaded", iniciar);
  else iniciar();
})();
