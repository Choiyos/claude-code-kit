#!/usr/bin/env node
/**
 * EXAMPLE: Custom Skill Activation Prompt Hook
 *
 * This is an EXAMPLE for projects with many custom skills that need
 * advanced keyword/intent matching via skill-rules.json.
 *
 * For most projects, Claude's native skill discovery (via SKILL.md description)
 * is sufficient. Only use this if you have 5+ skills and need precise matching.
 *
 * REQUIRES: npm install tsx (in the hooks directory)
 *
 * Usage:
 * 1. Copy to your project: .claude/hooks/skill-activation-prompt.ts
 * 2. Create wrapper: .claude/hooks/skill-activation-prompt.sh
 * 3. Register in .claude/settings.json under UserPromptSubmit
 * 4. Create .claude/skills/skill-rules.json with your skill definitions
 */

import { readFileSync, existsSync } from 'fs';
import { join } from 'path';

interface HookInput {
    session_id: string;
    prompt: string;
}

interface PromptTriggers {
    keywords?: string[];
    intentPatterns?: string[];
}

interface SkillRule {
    type: 'guardrail' | 'domain';
    enforcement: 'block' | 'suggest' | 'warn';
    priority: 'critical' | 'high' | 'medium' | 'low';
    promptTriggers?: PromptTriggers;
}

interface SkillRules {
    version: string;
    skills: Record<string, SkillRule>;
}

interface MatchedSkill {
    name: string;
    matchType: 'keyword' | 'intent';
    config: SkillRule;
}

function loadRules(path: string): SkillRules | null {
    try {
        if (existsSync(path)) {
            return JSON.parse(readFileSync(path, 'utf-8'));
        }
    } catch {
        // Silently skip invalid files
    }
    return null;
}

async function main() {
    try {
        const input = readFileSync(0, 'utf-8');
        const data: HookInput = JSON.parse(input);
        const prompt = data.prompt.toLowerCase();

        // Load global + project rules and merge
        const homeDir = process.env.HOME || process.env.USERPROFILE || '';
        const projectDir = process.env.CLAUDE_PROJECT_DIR || process.cwd();

        const globalRules = loadRules(join(homeDir, '.claude', 'skills', 'skill-rules.json'));
        const projectRules = loadRules(join(projectDir, '.claude', 'skills', 'skill-rules.json'));

        const mergedSkills: Record<string, SkillRule> = {};
        if (globalRules?.skills) Object.assign(mergedSkills, globalRules.skills);
        if (projectRules?.skills) Object.assign(mergedSkills, projectRules.skills); // project overrides global

        if (Object.keys(mergedSkills).length === 0) {
            process.exit(0);
        }

        const matchedSkills: MatchedSkill[] = [];

        for (const [skillName, config] of Object.entries(mergedSkills)) {
            const triggers = config.promptTriggers;
            if (!triggers) continue;

            // Keyword matching
            if (triggers.keywords?.some(kw => prompt.includes(kw.toLowerCase()))) {
                matchedSkills.push({ name: skillName, matchType: 'keyword', config });
                continue;
            }

            // Intent pattern matching
            if (triggers.intentPatterns?.some(pattern => {
                try {
                    return new RegExp(pattern, 'i').test(prompt);
                } catch {
                    return false; // Skip invalid regex
                }
            })) {
                matchedSkills.push({ name: skillName, matchType: 'intent', config });
            }
        }

        if (matchedSkills.length > 0) {
            let output = '\n--- SKILL ACTIVATION CHECK ---\n\n';

            const groups = {
                critical: matchedSkills.filter(s => s.config.priority === 'critical'),
                high: matchedSkills.filter(s => s.config.priority === 'high'),
                medium: matchedSkills.filter(s => s.config.priority === 'medium'),
                low: matchedSkills.filter(s => s.config.priority === 'low'),
            };

            if (groups.critical.length > 0) {
                output += 'CRITICAL (REQUIRED):\n';
                groups.critical.forEach(s => output += `  -> ${s.name}\n`);
                output += '\n';
            }
            if (groups.high.length > 0) {
                output += 'RECOMMENDED:\n';
                groups.high.forEach(s => output += `  -> ${s.name}\n`);
                output += '\n';
            }
            if (groups.medium.length > 0) {
                output += 'SUGGESTED:\n';
                groups.medium.forEach(s => output += `  -> ${s.name}\n`);
                output += '\n';
            }
            if (groups.low.length > 0) {
                output += 'OPTIONAL:\n';
                groups.low.forEach(s => output += `  -> ${s.name}\n`);
                output += '\n';
            }

            output += 'ACTION: Use Skill tool BEFORE responding\n';
            output += '---\n';

            console.log(output);
        }

        process.exit(0);
    } catch (err) {
        // Fail open - don't block on errors
        process.exit(0);
    }
}

main();
