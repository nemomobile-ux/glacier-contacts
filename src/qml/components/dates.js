.pragma library

// Dates in text fields: year-month-day, the same in all languages

// Empty text for a missing or invalid date
function toText(date) {
    if (!date || isNaN(date)) {
        return ""
    }
    const month = String(date.getMonth() + 1).padStart(2, "0")
    const day = String(date.getDate()).padStart(2, "0")
    return String(date.getFullYear()).padStart(4, "0") + "-" + month + "-" + day
}

// Midnight in local time, undefined for a text that is no date
function fromText(text) {
    const parts = /^\s*(\d{4})-(\d{1,2})-(\d{1,2})\s*$/.exec(text)
    if (!parts) {
        return undefined
    }
    const date = new Date(Number(parts[1]), Number(parts[2]) - 1, Number(parts[3]))
    // 2001-02-30 would become March 2
    return date.getMonth() === Number(parts[2]) - 1 && date.getDate() === Number(parts[3]) ? date : undefined
}
