.pragma library

// The contacts library uses six lines: street, city, region, post code, country, and post office box.
// A text field has one line, so the editor separates the parts with semicolons.
const PARTS = 6

function toText(address) {
    return address.split("\n").join("; ").replace(/[; ]+$/, "")
}

function fromText(text) {
    const parts = text.split(";").map(part => part.trim())
    while (parts.length < PARTS) {
        parts.push("")
    }
    return parts.slice(0, PARTS - 1).concat(parts.slice(PARTS - 1).join(" ").trim()).join("\n")
}

// The lines of a postal address in the order used in Czechia and most of Europe: street, post office box,
// post code with city, region, country. Empty parts get no line.
function toLines(address) {
    const parts = address.split("\n").map(part => part.trim())
    const lines = [parts[0], parts[5], [parts[3], parts[1]].filter(part => part).join(" "), parts[2], parts[4]]
    return lines.filter(line => line).join("\n")
}
