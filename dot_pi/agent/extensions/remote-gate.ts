/**
 * Remote gate: bash commands that change remote state (push, PRs, CI runs,
 * mutating API calls, uploads, publishes) need the user's Yes in a dialog.
 * Without a UI (subagents, print mode) they are blocked outright.
 *
 * shortcut: matches the command text, so a script that pushes internally
 * slips through; upgrade to a git pre-push hook / credential gate if that matters.
 */
import type { ExtensionAPI } from "@earendil-works/pi-coding-agent";

// `[^|;&\n]*` keeps a match inside one simple command, so `git log; echo push` does not trip it.
const S = String.raw`[^|;&\n]*`;
const PATTERNS: RegExp[] = [
	new RegExp(String.raw`\bgit\b${S}\spush\b`),
	new RegExp(
		String.raw`\bgh\s+(pr|issue|release|repo|label|gist|secret|variable|ruleset|cache)\s+` +
			String.raw`(create|edit|close|reopen|merge|delete|comment|review|ready|lock|unlock|` +
			String.raw`transfer|rename|archive|unarchive|fork|set|upload|sync|develop)\b`,
	),
	/\bgh\s+workflow\s+(run|enable|disable)\b/,
	/\bgh\s+run\s+(rerun|cancel|delete)\b/,
	new RegExp(String.raw`\bgh\s+api\b${S}(-X\s*|--method[\s=]+)(POST|PUT|PATCH|DELETE)\b`, "i"),
	new RegExp(String.raw`\bgh\s+api\b${S}\s(-f|-F|--field|--raw-field|--input)\b`),
	new RegExp(
		String.raw`\bglab\s+(mr|issue|release|repo|label|variable)\s+` +
			String.raw`(create|update|close|reopen|merge|delete|note|approve|revoke|fork|set|upload)\b`,
	),
	/\bglab\s+(ci|pipeline)\s+(run|retry|cancel|delete|trigger)\b/,
	new RegExp(String.raw`\bglab\s+api\b${S}(-X\s*|--method[\s=]+)(POST|PUT|PATCH|DELETE)\b`, "i"),
	new RegExp(String.raw`\bcurl\b${S}(-X\s*|--request[\s=]+)(POST|PUT|PATCH|DELETE)\b`, "i"),
	new RegExp(String.raw`\bcurl\b${S}\s(-d|--data\S*|-F|--form|-T|--upload-file|--json)\b`),
	/\b(uv|npm|pnpm|yarn|cargo|poetry|flit|hatch)\s+publish\b/,
	/\btwine\s+upload\b/,
];

export function isRemoteMutation(command: string): boolean {
	return PATTERNS.some((p) => p.test(command));
}

export default function (pi: ExtensionAPI) {
	pi.on("tool_call", async (event, ctx) => {
		if (event.toolName !== "bash") return undefined;
		const command = String(event.input.command ?? "");
		if (!isRemoteMutation(command)) return undefined;
		const reason =
			"Remote-changing command needs the user's explicit permission. " +
			"Stop and ask the user; do not retry or work around this gate.";
		if (!ctx.hasUI) return { block: true, reason: `${reason} (blocked: no UI to confirm)` };
		const choice = await ctx.ui.select(
			`This command changes remote state:\n\n  ${command}\n\nDid YOU ask for this exact action?`,
			["No, block it", "Yes, run it"],
		);
		return choice === "Yes, run it" ? undefined : { block: true, reason: `${reason} (user said no)` };
	});
}
