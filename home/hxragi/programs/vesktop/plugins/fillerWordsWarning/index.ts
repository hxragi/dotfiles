/*
 * Vencord, a Discord client mod
 * SPDX-License-Identifier: GPL-3.0-or-later
 */

import { definePluginSettings } from "@api/Settings";
import { confirmAction } from "@utils/discord";
import definePlugin, { OptionType } from "@utils/types";

import { findFillerWords, parseFillerWords } from "./matcher";

const DEFAULT_FILLER_WORDS = [
    "ну",
    "короче",
    "типа",
    "типа того",
    "как бы",
    "как бы то ни было",
    "вроде",
    "вроде как",
    "просто",
    "вообще",
    "вообще-то",
    "в общем",
    "в общем-то",
    "в принципе",
    "по сути",
    "по идее",
    "по факту",
    "реально",
    "конкретно",
    "практически",
    "буквально",
    "чисто",
    "походу",
    "как-то",
    "как-то так",
    "вот",
    "собственно",
    "собственно говоря",
    "так сказать",
    "так скажем",
    "скажем так",
    "честно говоря",
    "по правде говоря",
    "между прочим",
    "кстати",
    "кстати говоря",
    "как говорится",
    "на самом деле",
    "стало быть",
    "допустим",
    "значит",
    "то есть",
    "таким образом",
    "знаешь",
    "знаете",
    "понимаешь",
    "понимаете",
    "видишь ли",
    "видите ли",
    "слушай",
    "слушайте",
    "прикинь",
    "представляешь",
    "это самое",
    "что-то вроде",
    "всякое такое",
    "и так далее",
    "и тому подобное",
    "эээ",
    "ммм",
    "блин",
    "ёлки-палки",
    "капец",
    "жесть",
].join(", ");

const settings = definePluginSettings({
    words: {
        type: OptionType.STRING,
        description: "Слова-паразиты через запятую (регистр не важен)",
        default: DEFAULT_FILLER_WORDS,
    },
});

export default definePlugin({
    name: "FillerWordsWarning",
    description: "Предупреждает перед отправкой сообщения, если в нём есть слова-паразиты",
    tags: ["Chat", "Utility"],
    authors: [{ name: "hxragi", id: 0n }],
    settings,

    async onBeforeMessageSend(_channelId, messageObj) {
        const fillerWords = parseFillerWords(settings.store.words);
        const found = findFillerWords(messageObj.content, fillerWords);

        if (found.length === 0) {
            return;
        }

        const sendAnyway = await confirmAction({
            title: "Найдены слова-паразиты",
            subtitle: `Обнаружено: «${found.join("», «")}». Исправить сообщение или оставить так?`,
            confirmText: "Оставить так",
            cancelText: "Исправить",
        });

        if (!sendAnyway) {
            return { cancel: true };
        }
    },
});
