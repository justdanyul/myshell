.pragma library

// Matches every word of `q` against `text`: a word prefix scores best, then a
// substring, then a loose in-order character match. Returns { hit, score } with
// `hit` a set of matched character indexes, or null.
function match(q, text) {
    const t = text.toLowerCase(), hit = {};
    let score = 0;
    for (const w of q.toLowerCase().split(/\s+/).filter(Boolean)) {
        const sub = t.lastIndexOf(w);
        let word = -1;
        const words = /[a-z0-9]+/g;
        for (let m; word < 0 && (m = words.exec(t));)
            if (m[0].startsWith(w)) word = m.index;
        if (word >= 0 || sub >= 0) {
            const at = word >= 0 ? word : sub;
            for (let k = 0; k < w.length; k++) hit[at + k] = true;
            score += word >= 0 ? 60 : 30;
            continue;
        }
        let p = -1, gaps = 0;
        for (const ch of w) {
            const n = t.indexOf(ch, p + 1);
            if (n < 0) return null;
            if (p >= 0) gaps += n - p - 1;
            hit[n] = true;
            p = n;
        }
        if (gaps > w.length) return null;
        score += 20 - gaps;
    }
    return { hit: hit, score: score - text.length / 20 };
}

// Like match(), but a match in the part after `dim` (the name itself, not its
// trail) is preferred and scores higher.
function matchRow(q, row) {
    const own = row.dim ? match(q, row.text.slice(row.dim)) : null;
    if (!own) return match(q, row.text);
    const hit = {};
    for (const i in own.hit) hit[Number(i) + row.dim] = true;
    return { hit: hit, score: own.score + 50 };
}

// Filters and sorts rows ({ text, dim, ... }) by `q`, adding `hit` to each.
function rank(q, rows) {
    if (!q.trim()) return rows;
    const out = [];
    for (const row of rows) {
        const m = matchRow(q, row);
        if (m) out.push(Object.assign({ hit: m.hit, score: m.score }, row));
    }
    return out.sort((a, b) => b.score - a.score);
}

// Highlight positions for a row some other matcher (fzf) already accepted.
function hits(q, row) {
    const m = matchRow(q, row);
    if (m) return m.hit;
    const t = row.text.toLowerCase(), hit = {};
    let p = -1;
    for (const ch of q.toLowerCase().replace(/\s+/g, "")) {
        const n = t.indexOf(ch, p + 1);
        if (n < 0) break;
        hit[n] = true;
        p = n;
    }
    return hit;
}

// StyledText markup: matched characters bold in `matchInk`, the first `dim`
// characters in `dimInk`, the rest in `ink`.
function markup(text, dim, hit, ink, dimInk, matchInk) {
    let out = "", open = "";
    for (let i = 0; i < text.length; i++) {
        const on = hit && hit[i];
        const look = on ? matchInk : i < dim ? dimInk : ink;
        if (look !== open) {
            if (open) out += open === matchInk ? "</b></font>" : "</font>";
            out += "<font color=\"" + look + "\">" + (on ? "<b>" : "");
            open = look;
        }
        const ch = text[i];
        out += ch === "&" ? "&amp;" : ch === "<" ? "&lt;" : ch === ">" ? "&gt;" : ch;
    }
    if (open) out += open === matchInk ? "</b></font>" : "</font>";
    return out;
}
