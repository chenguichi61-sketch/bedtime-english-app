import SwiftUI
import AVFoundation

// MARK: - Data

struct Sentence {
    let en: String
    let zh: String
}

struct SpellingWord {
    let word: String
    let zh: String
}

struct Story {
    let title: String
    let sentences: [Sentence]
    let spelling: [SpellingWord]
}

let stories: [Story] = [
    Story(
        title: "睡不着的夜晚",
        sentences: [
            Sentence(en: "I cannot sleep tonight.", zh: "我今晚睡不着。"),
            Sentence(en: "The room is quiet.", zh: "房间很安静。"),
            Sentence(en: "I look at the moon.", zh: "我看着月亮。"),
            Sentence(en: "The moon is bright.", zh: "月亮很亮。"),
            Sentence(en: "I drink some water.", zh: "我喝一点水。"),
            Sentence(en: "I read a short story.", zh: "我读一个短故事。"),
            Sentence(en: "The story is easy.", zh: "这个故事很容易。"),
            Sentence(en: "I learn one new word.", zh: "我学一个新单词。"),
            Sentence(en: "Now I feel sleepy.", zh: "现在我觉得困了。"),
            Sentence(en: "Good night.", zh: "晚安。")
        ],
        spelling: [
            SpellingWord(word: "sleep", zh: "睡觉"),
            SpellingWord(word: "moon", zh: "月亮"),
            SpellingWord(word: "water", zh: "水"),
            SpellingWord(word: "story", zh: "故事"),
            SpellingWord(word: "night", zh: "夜晚")
        ]
    ),
    Story(
        title: "我的一天",
        sentences: [
            Sentence(en: "I wake up early.", zh: "我早早醒来。"),
            Sentence(en: "I wash my face.", zh: "我洗脸。"),
            Sentence(en: "I drink hot water.", zh: "我喝热水。"),
            Sentence(en: "I eat breakfast.", zh: "我吃早餐。"),
            Sentence(en: "I go for a walk.", zh: "我去散步。"),
            Sentence(en: "The sun is warm.", zh: "太阳很暖和。"),
            Sentence(en: "I study English today.", zh: "我今天学英语。"),
            Sentence(en: "I am tired at night.", zh: "我晚上累了。"),
            Sentence(en: "I go to bed.", zh: "我去睡觉。"),
            Sentence(en: "Tomorrow is a new day.", zh: "明天是新的一天。")
        ],
        spelling: [
            SpellingWord(word: "early", zh: "早"),
            SpellingWord(word: "face", zh: "脸"),
            SpellingWord(word: "breakfast", zh: "早餐"),
            SpellingWord(word: "warm", zh: "暖和"),
            SpellingWord(word: "tired", zh: "累")
        ]
    ),
    Story(
        title: "我从零开始",
        sentences: [
            Sentence(en: "I am new to English.", zh: "我是英语新手。"),
            Sentence(en: "English is not easy.", zh: "英语不容易。"),
            Sentence(en: "But I can learn.", zh: "但是我能学。"),
            Sentence(en: "I read one sentence.", zh: "我读一个句子。"),
            Sentence(en: "I say it slowly.", zh: "我慢慢地说它。"),
            Sentence(en: "I say it again.", zh: "我再说一遍。"),
            Sentence(en: "Now I understand.", zh: "现在我懂了。"),
            Sentence(en: "Small steps every day.", zh: "每天一小步。"),
            Sentence(en: "I do not give up.", zh: "我不放弃。"),
            Sentence(en: "I can do it.", zh: "我能做到。")
        ],
        spelling: [
            SpellingWord(word: "learn", zh: "学"),
            SpellingWord(word: "sentence", zh: "句子"),
            SpellingWord(word: "slowly", zh: "慢慢地"),
            SpellingWord(word: "again", zh: "再一次"),
            SpellingWord(word: "understand", zh: "懂")
        ]
    )
]

let glossary: [String: String] = [
    "i": "我", "cannot": "不能", "sleep": "睡觉", "tonight": "今晚",
    "the": "这个/那个", "room": "房间", "is": "是", "quiet": "安静的",
    "look": "看", "at": "在/向", "moon": "月亮", "bright": "明亮的",
    "drink": "喝", "some": "一些", "water": "水", "read": "读",
    "a": "一个", "short": "短的", "story": "故事", "easy": "容易的",
    "learn": "学", "one": "一", "new": "新的", "word": "单词",
    "now": "现在", "feel": "觉得", "sleepy": "困的", "good": "好的",
    "night": "夜晚", "wake": "醒来", "up": "起来", "early": "早",
    "wash": "洗", "my": "我的", "face": "脸", "hot": "热的",
    "eat": "吃", "breakfast": "早餐", "go": "去", "for": "为了",
    "walk": "散步", "sun": "太阳", "warm": "暖和的", "study": "学习",
    "english": "英语", "today": "今天", "am": "是", "tired": "累的",
    "to": "去/到", "bed": "床", "tomorrow": "明天", "day": "一天",
    "not": "不", "but": "但是", "can": "能", "sentence": "句子",
    "say": "说", "it": "它", "slowly": "慢慢地", "again": "再一次",
    "understand": "懂", "small": "小的", "steps": "步子", "every": "每",
    "do": "做", "give": "给/放弃（give up）"
]

struct WordInfo: Identifiable {
    let word: String
    let gloss: String
    var id: String { word }
}

// MARK: - Speech

final class Speaker: NSObject, ObservableObject, AVSpeechSynthesizerDelegate {
    @Published var isLooping = false
    private let synth = AVSpeechSynthesizer()
    private var loopSentences: [String] = []
    private var lastUtterance: AVSpeechUtterance?

    override init() {
        super.init()
        synth.delegate = self
        try? AVAudioSession.sharedInstance().setCategory(.playback, mode: .spokenAudio)
        try? AVAudioSession.sharedInstance().setActive(true)
    }

    private func utterance(_ text: String, slow: Bool) -> AVSpeechUtterance {
        let u = AVSpeechUtterance(string: text)
        u.voice = AVSpeechSynthesisVoice(language: "en-US")
        u.rate = slow ? 0.34 : 0.47
        u.postUtteranceDelay = 0.55
        return u
    }

    func speak(_ text: String, slow: Bool) {
        stop()
        synth.speak(utterance(text, slow: slow))
    }

    func loop(_ sentences: [String]) {
        stop()
        loopSentences = sentences
        isLooping = true
        queueLoop()
    }

    private func queueLoop() {
        for (index, sentence) in loopSentences.enumerated() {
            let u = utterance(sentence, slow: true)
            if index == loopSentences.count - 1 {
                lastUtterance = u
            }
            synth.speak(u)
        }
    }

    func stop() {
        isLooping = false
        lastUtterance = nil
        if synth.isSpeaking {
            synth.stopSpeaking(at: .immediate)
        }
    }

    func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
        if isLooping, let last = lastUtterance, utterance === last {
            queueLoop()
        }
    }
}

// MARK: - Flow layout for tappable words

struct FlowLayout: Layout {
    var spacing: CGFloat = 10

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let maxWidth = proposal.width ?? 320
        var x: CGFloat = 0
        var y: CGFloat = 0
        var rowHeight: CGFloat = 0
        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if x > 0, x + size.width > maxWidth {
                x = 0
                y += rowHeight + spacing
                rowHeight = 0
            }
            x += size.width + spacing
            rowHeight = max(rowHeight, size.height)
        }
        return CGSize(width: maxWidth, height: y + rowHeight)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        var x = bounds.minX
        var y = bounds.minY
        var rowHeight: CGFloat = 0
        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if x > bounds.minX, x + size.width > bounds.maxX {
                x = bounds.minX
                y += rowHeight + spacing
                rowHeight = 0
            }
            subview.place(at: CGPoint(x: x, y: y), proposal: ProposedViewSize(size))
            x += size.width + spacing
            rowHeight = max(rowHeight, size.height)
        }
    }
}

// MARK: - Main view

struct ContentView: View {
    @AppStorage("storyIndex") private var storyIndex = 0
    @AppStorage("sentenceIndex") private var sentenceIndex = 0
    @AppStorage("showChinese") private var showChinese = true
    @StateObject private var speaker = Speaker()
    @State private var selectedWord: WordInfo?

    private var story: Story { stories[min(max(storyIndex, 0), stories.count - 1)] }
    private var sentence: Sentence {
        story.sentences[min(max(sentenceIndex, 0), story.sentences.count - 1)]
    }

    var body: some View {
        TabView {
            readingTab
                .tabItem { Label("读故事", systemImage: "moon.stars.fill") }
            SpellingView(speaker: speaker)
                .tabItem { Label("拼写", systemImage: "pencil") }
        }
        .tint(.yellow)
    }

    private var readingTab: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Text("睡前英语")
                    .font(.largeTitle.bold())
                Text("真零基础 · 一次一句 · 点词看中文")
                    .foregroundColor(.secondary)

                storyPicker

                Text("第 \(sentenceIndex + 1) / \(story.sentences.count) 句")
                    .font(.subheadline)
                    .foregroundColor(.secondary)

                FlowLayout(spacing: 8) {
                    ForEach(Array(sentence.en.split(separator: " ").enumerated()), id: \.offset) { _, raw in
                        let clean = raw.lowercased().trimmingCharacters(in: CharacterSet(charactersIn: ".,!?"))
                        Button {
                            selectedWord = WordInfo(word: clean, gloss: glossary[clean] ?? "（暂无解释）")
                        } label: {
                            Text(String(raw))
                                .font(.system(size: 34, weight: .bold))
                                .foregroundColor(selectedWord?.word == clean ? .yellow : .primary)
                        }
                    }
                }
                .padding(18)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.white.opacity(0.07))
                .cornerRadius(18)

                if showChinese {
                    Text(sentence.zh)
                        .font(.title3)
                        .foregroundColor(.secondary)
                }

                if let info = selectedWord {
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text(info.word).font(.title2.bold())
                            Text(info.gloss).foregroundColor(.secondary)
                        }
                        Spacer()
                        Button("听这个词") { speaker.speak(info.word, slow: true) }
                            .buttonStyle(.borderedProminent)
                    }
                    .padding(16)
                    .background(Color.yellow.opacity(0.14))
                    .cornerRadius(16)
                }

                HStack(spacing: 12) {
                    Button("🐢 慢读") { speaker.speak(sentence.en, slow: true) }
                    Button("🔊 正常读") { speaker.speak(sentence.en, slow: false) }
                    Button(showChinese ? "藏中文" : "看中文") { showChinese.toggle() }
                }
                .buttonStyle(.bordered)
                .font(.headline)

                if speaker.isLooping {
                    Button("⏹ 停下循环") { speaker.stop() }
                        .buttonStyle(.borderedProminent)
                        .font(.headline)
                } else {
                    Button("🌙 循环听整篇（闭眼听）") {
                        speaker.loop(story.sentences.map { $0.en })
                    }
                    .buttonStyle(.borderedProminent)
                    .font(.headline)
                }

                HStack {
                    Button("← 上一句") { move(-1) }
                        .disabled(sentenceIndex <= 0)
                    Spacer()
                    Button("下一句 →") { move(1) }
                        .disabled(sentenceIndex >= story.sentences.count - 1)
                }
                .font(.title3.bold())
                .padding(.top, 8)
            }
            .padding(20)
        }
        .background(Color(red: 0.05, green: 0.07, blue: 0.13).ignoresSafeArea())
    }

    private var storyPicker: some View {
        HStack(spacing: 10) {
            ForEach(Array(stories.enumerated()), id: \.offset) { index, item in
                Button(item.title) {
                    storyIndex = index
                    sentenceIndex = 0
                    selectedWord = nil
                    speaker.stop()
                }
                .font(.subheadline.bold())
                .padding(.horizontal, 12)
                .padding(.vertical, 9)
                .background(index == storyIndex ? Color.yellow : Color.white.opacity(0.1))
                .foregroundColor(index == storyIndex ? .black : .primary)
                .cornerRadius(999)
            }
        }
    }

    private func move(_ delta: Int) {
        sentenceIndex = min(max(sentenceIndex + delta, 0), story.sentences.count - 1)
        selectedWord = nil
        speaker.stop()
    }
}

// MARK: - Spelling

struct SpellingView: View {
    @ObservedObject var speaker: Speaker
    @AppStorage("storyIndex") private var storyIndex = 0
    @State private var wordIndex = 0
    @State private var answer = ""
    @State private var result = ""
    @State private var correct = false

    private var story: Story { stories[min(max(storyIndex, 0), stories.count - 1)] }
    private var item: SpellingWord {
        story.spelling[min(max(wordIndex, 0), story.spelling.count - 1)]
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                Text("拼写小练")
                    .font(.largeTitle.bold())
                Text("会读不算会，拼出来才算。不计时，慢慢来。")
                    .foregroundColor(.secondary)

                Text("《\(story.title)》第 \(wordIndex + 1) / \(story.spelling.count) 个")
                    .foregroundColor(.secondary)

                VStack(alignment: .leading, spacing: 10) {
                    Text(item.zh).font(.system(size: 36, weight: .bold))
                    Text(hint)
                        .font(.system(size: 28, design: .monospaced))
                        .foregroundColor(.yellow)
                }
                .padding(18)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.white.opacity(0.07))
                .cornerRadius(18)

                Button("🔊 听这个词") { speaker.speak(item.word, slow: true) }
                    .buttonStyle(.bordered)
                    .font(.headline)

                TextField("在这里拼英文", text: $answer)
                    .font(.title2)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled(true)
                    .padding(14)
                    .background(Color.white.opacity(0.08))
                    .cornerRadius(12)

                HStack(spacing: 12) {
                    Button("检查") { check() }
                        .buttonStyle(.borderedProminent)
                    Button("看答案") {
                        result = "答案是 \(item.word)"
                        correct = false
                    }
                    .buttonStyle(.bordered)
                    Button("下一个 →") { next() }
                        .buttonStyle(.bordered)
                }
                .font(.headline)

                if !result.isEmpty {
                    Text(result)
                        .font(.title3.bold())
                        .foregroundColor(correct ? .green : .orange)
                }
            }
            .padding(20)
        }
        .background(Color(red: 0.05, green: 0.07, blue: 0.13).ignoresSafeArea())
        .onChange(of: storyIndex) { _ in
            wordIndex = 0
            answer = ""
            result = ""
        }
    }

    private var hint: String {
        let first = String(item.word.prefix(1))
        let rest = String(repeating: "_ ", count: max(item.word.count - 1, 0))
        return first + " " + rest
    }

    private func check() {
        let typed = answer.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        if typed == item.word {
            result = "对了：\(item.word) = \(item.zh)"
            correct = true
        } else {
            result = "还差一点，再听一次慢慢拼。"
            correct = false
        }
    }

    private func next() {
        wordIndex = (wordIndex + 1) % story.spelling.count
        answer = ""
        result = ""
        correct = false
    }
}
