import { readFileSync, statSync } from "node:fs";
import type { ExtensionAPI } from "@mariozechner/pi-coding-agent";

interface CachedSkill {
	mtimeMs: number;
	always: boolean;
	reminder?: string;
	body: string;
}

const cache = new Map<string, CachedSkill>();
const ACTIVATION_MESSAGE_TYPE = "auto-skill-activation";

function splitSkill(markdown: string): { frontmatter?: string; body: string } {
	const match = markdown.match(/^---\r?\n([\s\S]*?)\r?\n---(?:\r?\n|$)([\s\S]*)$/);
	if (!match) return { body: markdown.trim() };
	return { frontmatter: match[1], body: match[2].trim() };
}

function extractMetadataBlock(frontmatter: string | undefined): string | undefined {
	if (!frontmatter) return undefined;
	const match = frontmatter.match(/^metadata:\s*\r?\n((?:^[ \t].*(?:\r?\n|$))*)/m);
	return match?.[1];
}

function hasAlwaysTrue(metadata: string | undefined): boolean {
	if (!metadata) return false;
	return /(?:^|\n)[ \t]+always\s*:\s*(?:true|"true"|'true')\s*$/m.test(metadata);
}

function extractReminder(metadata: string | undefined): string | undefined {
	if (!metadata) return undefined;

	const block = metadata.match(/(?:^|\n)[ \t]+reminder\s*:\s*[|>]\s*\r?\n((?:^[ \t]{4,}.*(?:\r?\n|$))*)/m)?.[1];
	if (block) {
		const lines = block
			.split(/\r?\n/)
			.map((line) => line.replace(/^[ \t]{4}/, ""))
			.filter((line) => line.trim().length > 0);
		if (lines.length > 0) return lines.join("\n");
	}

	const inline = metadata.match(/(?:^|\n)[ \t]+reminder\s*:\s*(.+?)\s*$/m)?.[1]?.trim();
	if (!inline) return undefined;
	return inline.replace(/^['"]|['"]$/g, "");
}

function readCachedSkill(filePath: string): CachedSkill | undefined {
	try {
		const { mtimeMs } = statSync(filePath);
		const cached = cache.get(filePath);
		if (cached && cached.mtimeMs === mtimeMs) return cached;

		const content = readFileSync(filePath, "utf8");
		const { frontmatter, body } = splitSkill(content);
		const metadata = extractMetadataBlock(frontmatter);
		const next: CachedSkill = {
			mtimeMs,
			always: hasAlwaysTrue(metadata),
			reminder: extractReminder(metadata),
			body,
		};
		cache.set(filePath, next);
		return next;
	} catch {
		return undefined;
	}
}

function getAutoSkills(skills: Array<{ name: string; filePath: string }> | undefined) {
	if (!skills?.length) return [];

	const seen = new Set<string>();
	const autoSkills: Array<{ name: string; filePath: string; reminder?: string; body: string }> = [];

	for (const skill of skills) {
		if (seen.has(skill.filePath)) continue;
		seen.add(skill.filePath);

		const loaded = readCachedSkill(skill.filePath);
		if (!loaded?.always) continue;

		autoSkills.push({
			name: skill.name,
			filePath: skill.filePath,
			reminder: loaded.reminder,
			body: loaded.body,
		});
	}

	return autoSkills;
}

function buildActivationText(skills: Array<{ name: string; filePath: string; body: string }>): string {
	return [
		"Auto-activated skills loaded by default:",
		...skills.map(
			(skill) =>
				`\n<auto-activated-skill name="${skill.name}" path="${skill.filePath}">\n${skill.body}\n</auto-activated-skill>`,
		),
	].join("\n");
}

function buildReminderText(skills: Array<{ name: string; reminder?: string }>): string | undefined {
	const reminders = skills
		.map((skill) => (skill.reminder ? `- ${skill.name}: ${skill.reminder}` : undefined))
		.filter((value): value is string => Boolean(value));

	if (reminders.length === 0) return undefined;

	return ["Active skill reminders:", ...reminders].join("\n");
}

export default function alwaysOnSkils(pi: ExtensionAPI) {
	pi.on("before_agent_start", async (event, ctx) => {
		const autoSkills = getAutoSkills(event.systemPromptOptions.skills);
		if (autoSkills.length === 0) return;

		const hasActivationMessage = ctx.sessionManager.getBranch().some(
			(entry: { type: string; customType?: string }) =>
				entry.type === "custom" && entry.customType === ACTIVATION_MESSAGE_TYPE,
		);

		const reminder = buildReminderText(autoSkills);
		const result: { systemPrompt?: string; message?: { customType: string; content: string; display: boolean } } = {};

		if (!hasActivationMessage) {
			result.message = {
				customType: ACTIVATION_MESSAGE_TYPE,
				content: buildActivationText(autoSkills),
				display: false,
			};
		}

		if (reminder) {
			result.systemPrompt = `${event.systemPrompt}\n\n${reminder}`;
		}

		return Object.keys(result).length > 0 ? result : undefined;
	});
}
