.pragma library
.import "Canto_1.js" as C1
.import "Canto_2.js" as C2
.import "Canto_3.js" as C3
.import "Canto_4.js" as C4
.import "Canto_5.js" as C5
.import "Canto_6.js" as C6
.import "Canto_7.js" as C7
.import "Canto_8.js" as C8
.import "Canto_9.js" as C9
.import "Canto_10.js" as C10
.import "Canto_11.js" as C11
.import "Canto_12.js" as C12

var cantos = [
    {"number": 1, "name_en": "Creation", "name_hi": "सृष्टि", "chapters_count": 19},
    {"number": 2, "name_en": "The Cosmic Manifestation", "name_hi": "ब्रह्माण्ड प्रकटीकरण", "chapters_count": 10},
    {"number": 3, "name_en": "The Status Quo", "name_hi": "यथास्थिति", "chapters_count": 33},
    {"number": 4, "name_en": "The Creation of the Fourth Order", "name_hi": "सृष्टि का विस्तार", "chapters_count": 31},
    {"number": 5, "name_en": "The Creative Impetus", "name_hi": "रचनात्मक प्रेरणा", "chapters_count": 26},
    {"number": 6, "name_en": "Prescribed Duties for Mankind", "name_hi": "मानव कर्तव्य", "chapters_count": 19},
    {"number": 7, "name_en": "The Science of God", "name_hi": "भगवद् विज्ञान", "chapters_count": 15},
    {"number": 8, "name_en": "Withdrawal of the Cosmic Creations", "name_hi": "ब्रह्माण्डीय प्रलय", "chapters_count": 24},
    {"number": 9, "name_en": "Liberation", "name_hi": "मुक्ति", "chapters_count": 24},
    {"number": 10, "name_en": "The Summum Bonum", "name_hi": "परम तत्व (श्री कृष्ण लीला)", "chapters_count": 90},
    {"number": 11, "name_en": "General History", "name_hi": "सामान्य इतिहास", "chapters_count": 31},
    {"number": 12, "name_en": "The Age of Deterioration", "name_hi": "कलयुग तथा प्रलय", "chapters_count": 13}
];

var cantoModules = {
    1: C1, 2: C2, 3: C3, 4: C4, 5: C5, 6: C6,
    7: C7, 8: C8, 9: C9, 10: C10, 11: C11, 12: C12
};

var loadedCantos = {};
var cantoChapters = {};

function getCantos() {
    return cantos;
}

function loadCanto(cantoNum) {
    if (loadedCantos[cantoNum]) {
        return loadedCantos[cantoNum];
    }
    var mod = cantoModules[cantoNum];
    if (mod && typeof mod.getVerses === "function") {
        var rawVerses = mod.getVerses();
        var verses = [];
        
        // Map lean minified keys to UI properties
        for (var i = 0; i < rawVerses.length; i++) {
            var rv = rawVerses[i];
            verses.push({
                reference: rv.r,
                canto_number: rv.c,
                chapter_number: rv.ch,
                verse_number: rv.vn,
                speaker: rv.spk,
                speaker_hindi: rv.spk_h,
                devanagari: rv.dev,
                verse_text: rv.txt,
                saral_lipiyantaran: rv.saral,
                eli5_english: rv.eli5,
                synonyms_english: rv.syn,
                translation_english: rv.trans,
                purport_english: rv.purp
            });
        }
        
        loadedCantos[cantoNum] = verses;
        
        // Build chapter index
        var chMap = {};
        for (var j = 0; j < verses.length; j++) {
            var ch = verses[j].chapter_number;
            if (!chMap[ch]) chMap[ch] = [];
            chMap[ch].push(verses[j]);
        }
        cantoChapters[cantoNum] = chMap;
        return verses;
    }
    return [];
}

function getChaptersForCanto(cantoNum) {
    loadCanto(cantoNum);
    var chMap = cantoChapters[cantoNum] || {};
    var chKeys = Object.keys(chMap).map(Number).sort(function(a, b) { return a - b; });
    return chKeys;
}

function getVersesForChapter(cantoNum, chNum) {
    loadCanto(cantoNum);
    var chMap = cantoChapters[cantoNum] || {};
    return chMap[chNum] || [];
}

function findVerse(cantoNum, chNum, verseNum) {
    var list = getVersesForChapter(cantoNum, chNum);
    for (var i = 0; i < list.length; i++) {
        if (String(list[i].verse_number) === String(verseNum)) {
            return list[i];
        }
    }
    return list.length > 0 ? list[0] : null;
}
