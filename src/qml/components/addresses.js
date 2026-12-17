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
