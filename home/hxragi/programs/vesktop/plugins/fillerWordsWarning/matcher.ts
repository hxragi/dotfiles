const IGNORED_SEGMENTS_RE = /```[\s\S]*?```|`[^`]*`|https?:\/\/\S+|<[@#&!a-zA-Z0-9:_]+>/g;

function escapeRegExp(value: string): string {
    return value.replace(/[.*+?^${}()|[\]\\]/g, "\\$&");
}

export function parseFillerWords(raw: string): string[] {
    return raw
        .split(/[,\n]/)
        .map(word => word.trim())
        .filter(Boolean);
}

export function findFillerWords(content: string, words: readonly string[]): string[] {
    if (!content.trim() || words.length === 0) {
        return [];
    }

    const sanitized = content.replace(IGNORED_SEGMENTS_RE, " ");
    const uniqueSorted = [...new Set(words.map(w => w.trim()).filter(Boolean))]
        .sort((a, b) => b.length - a.length);

    if (uniqueSorted.length === 0) {
        return [];
    }

    const pattern = uniqueSorted.map(escapeRegExp).join("|");
    const regex = new RegExp(`(?<![\\p{L}\\p{N}_])(?:${pattern})(?![\\p{L}\\p{N}_])`, "giu");

    const found = new Map<string, string>();
    for (const match of sanitized.matchAll(regex)) {
        const matched = match[0];
        const key = matched.toLowerCase();
        if (!found.has(key)) {
            found.set(key, matched);
        }
    }

    return [...found.values()];
}
