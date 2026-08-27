import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import qs.Commons
import qs.Ui
import "SBModel.js" as SBModel

Panel {
  id: root
  moduleName: "srimad-bhagavatam"
  ipcTarget: "srimad-bhagavatam"
  manageIpc: false

  property var anchorItem: null
  property bool openedFromHotkey: false
  property var hostWidget: null
  readonly property var barIdentity: hostWidget || root

  property int selectedCantoIndex: 0
  property int selectedChapterIndex: 0
  property int selectedVerseIndex: 0
  property var currentVerse: null

  function open() {
    openedFromHotkey = false
    setCenterHoverRevealSuppressed(false)
    root.controller.show()
    initUi()
    Qt.callLater(function() {
      if (root.opened) setCenterHoverRevealSuppressed(true)
    })
  }

  function openFromHotkey() {
    openedFromHotkey = true
    root.controller.show()
    initUi()
    Qt.callLater(function() {
      if (root.opened) setCenterHoverRevealSuppressed(true)
    })
  }

  function close() {
    setCenterHoverRevealSuppressed(false)
    root.controller.hide()
  }

  function toggle() {
    if (root.opened) root.close()
    else root.open()
  }

  function switchPanel(direction) {
    if (root.bar && typeof root.bar.switchPanelFrom === "function")
      return root.bar.switchPanelFrom(root.barIdentity, direction)
    return false
  }

  function setCenterHoverRevealSuppressed(value) {
    if (root.bar && "centerHoverRevealSuppressed" in root.bar)
      root.bar.centerHoverRevealSuppressed = value
  }

  Component.onCompleted: {
    initUi()
  }

  function initUi() {
    updateCantoModel()
    updateChapterModel()
    updateVerseModel()
    loadSelectedVerse()
  }

  function updateCantoModel() {
    var list = []
    var cantos = SBModel.getCantos()
    for (var i = 0; i < cantos.length; i++) {
      list.push("Canto " + cantos[i].number + ": " + cantos[i].name_hi)
    }
    cantoCombo.model = list
    cantoCombo.currentIndex = root.selectedCantoIndex
  }

  function updateChapterModel() {
    var cantoNum = root.selectedCantoIndex + 1
    var chs = SBModel.getChaptersForCanto(cantoNum)
    var list = []
    for (var i = 0; i < chs.length; i++) {
      list.push("Chapter " + chs[i])
    }
    chapterCombo.model = list
    if (root.selectedChapterIndex >= list.length) {
      root.selectedChapterIndex = 0
    }
    chapterCombo.currentIndex = root.selectedChapterIndex
  }

  function updateVerseModel() {
    var cantoNum = root.selectedCantoIndex + 1
    var chs = SBModel.getChaptersForCanto(cantoNum)
    var chNum = (chs.length > root.selectedChapterIndex) ? chs[root.selectedChapterIndex] : 1
    var verses = SBModel.getVersesForChapter(cantoNum, chNum)
    var list = []
    for (var i = 0; i < verses.length; i++) {
      list.push("Text " + verses[i].verse_number)
    }
    verseCombo.model = list
    if (root.selectedVerseIndex >= list.length) {
      root.selectedVerseIndex = 0
    }
    verseCombo.currentIndex = root.selectedVerseIndex
  }

  function loadSelectedVerse() {
    var cantoNum = root.selectedCantoIndex + 1
    var chs = SBModel.getChaptersForCanto(cantoNum)
    var chNum = (chs.length > root.selectedChapterIndex) ? chs[root.selectedChapterIndex] : 1
    var verses = SBModel.getVersesForChapter(cantoNum, chNum)
    if (verses.length > root.selectedVerseIndex) {
      root.currentVerse = verses[root.selectedVerseIndex]
    } else if (verses.length > 0) {
      root.currentVerse = verses[0]
    }
  }

  function prevVerse() {
    if (root.selectedVerseIndex > 0) {
      root.selectedVerseIndex--
      verseCombo.currentIndex = root.selectedVerseIndex
      loadSelectedVerse()
    } else if (root.selectedChapterIndex > 0) {
      root.selectedChapterIndex--
      chapterCombo.currentIndex = root.selectedChapterIndex
      updateVerseModel()
      var cantoNum = root.selectedCantoIndex + 1
      var chs = SBModel.getChaptersForCanto(cantoNum)
      var chNum = chs[root.selectedChapterIndex]
      var verses = SBModel.getVersesForChapter(cantoNum, chNum)
      root.selectedVerseIndex = Math.max(0, verses.length - 1)
      verseCombo.currentIndex = root.selectedVerseIndex
      loadSelectedVerse()
    } else if (root.selectedCantoIndex > 0) {
      root.selectedCantoIndex--
      cantoCombo.currentIndex = root.selectedCantoIndex
      updateChapterModel()
      var cantoNum = root.selectedCantoIndex + 1
      var chs = SBModel.getChaptersForCanto(cantoNum)
      root.selectedChapterIndex = Math.max(0, chs.length - 1)
      chapterCombo.currentIndex = root.selectedChapterIndex
      updateVerseModel()
      var chNum = chs[root.selectedChapterIndex]
      var verses = SBModel.getVersesForChapter(cantoNum, chNum)
      root.selectedVerseIndex = Math.max(0, verses.length - 1)
      verseCombo.currentIndex = root.selectedVerseIndex
      loadSelectedVerse()
    }
  }

  function nextVerse() {
    var cantoNum = root.selectedCantoIndex + 1
    var chs = SBModel.getChaptersForCanto(cantoNum)
    var chNum = (chs.length > root.selectedChapterIndex) ? chs[root.selectedChapterIndex] : 1
    var verses = SBModel.getVersesForChapter(cantoNum, chNum)
    if (root.selectedVerseIndex < verses.length - 1) {
      root.selectedVerseIndex++
      verseCombo.currentIndex = root.selectedVerseIndex
      loadSelectedVerse()
    } else if (root.selectedChapterIndex < chs.length - 1) {
      root.selectedChapterIndex++
      chapterCombo.currentIndex = root.selectedChapterIndex
      updateVerseModel()
      root.selectedVerseIndex = 0
      verseCombo.currentIndex = 0
      loadSelectedVerse()
    } else if (root.selectedCantoIndex < 11) {
      root.selectedCantoIndex++
      cantoCombo.currentIndex = root.selectedCantoIndex
      updateChapterModel()
      root.selectedChapterIndex = 0
      chapterCombo.currentIndex = 0
      updateVerseModel()
      root.selectedVerseIndex = 0
      verseCombo.currentIndex = 0
      loadSelectedVerse()
    }
  }

  function randomVerse() {
    var randCanto = Math.floor(Math.random() * 12) + 1
    root.selectedCantoIndex = randCanto - 1
    cantoCombo.currentIndex = root.selectedCantoIndex
    updateChapterModel()
    
    var chs = SBModel.getChaptersForCanto(randCanto)
    if (chs.length > 0) {
      var randChIdx = Math.floor(Math.random() * chs.length)
      root.selectedChapterIndex = randChIdx
      chapterCombo.currentIndex = randChIdx
      updateVerseModel()
      
      var chNum = chs[randChIdx]
      var verses = SBModel.getVersesForChapter(randCanto, chNum)
      if (verses.length > 0) {
        var randVIdx = Math.floor(Math.random() * verses.length)
        root.selectedVerseIndex = randVIdx
        verseCombo.currentIndex = randVIdx
        root.currentVerse = verses[randVIdx]
      }
    }
  }

  IpcHandler {
    target: root.ipcTarget

    function open(): void { root.openFromHotkey() }
    function close(): void { root.close() }
    function show(): void { root.openFromHotkey() }
    function hide(): void { root.close() }
    function toggle(): void { root.toggle() }
  }

  KeyboardPanel {
    id: panel
    anchorItem: root.anchorItem
    owner: root.barIdentity
    bar: root.bar
    open: root.opened
    centerOnBar: true
    focusTarget: keyCatcher
    contentWidth: panel.fittedContentWidth(Style.space(640))
    contentHeight: panel.fittedContentHeight(Style.space(660))

    PanelKeyCatcher {
      id: keyCatcher
      anchors.fill: parent
      onCloseRequested: root.close()
      onTabRequested: function(direction) { root.switchPanel(direction) }

      Item {
        anchors.fill: parent
        implicitWidth: panel.contentWidth
        implicitHeight: panel.contentHeight

        Rectangle {
          anchors.fill: parent
          color: "#16171E"
          radius: 8
          clip: true

          ColumnLayout {
            anchors.fill: parent
            anchors.margins: Style.space(12)
            spacing: Style.space(10)

            // Header Row
            RowLayout {
              Layout.fillWidth: true
              spacing: Style.space(8)

              Text {
                text: "📚 श्रीमद्भागवतम्"
                color: "#FBBF24"
                font.pixelSize: 18
                font.bold: true
              }

              Item { Layout.fillWidth: true }

              Button {
                text: "🎲 Random"
                onClicked: root.randomVerse()
              }
            }

            // Dropdown Selectors (Canto, Chapter, Verse)
            RowLayout {
              Layout.fillWidth: true
              spacing: Style.space(8)

              ComboBox {
                id: cantoCombo
                Layout.preferredWidth: Style.space(200)
                onActivated: function(index) {
                  root.selectedCantoIndex = index
                  root.selectedChapterIndex = 0
                  root.selectedVerseIndex = 0
                  root.updateChapterModel()
                  root.updateVerseModel()
                  root.loadSelectedVerse()
                }
              }

              ComboBox {
                id: chapterCombo
                Layout.fillWidth: true
                onActivated: function(index) {
                  root.selectedChapterIndex = index
                  root.selectedVerseIndex = 0
                  root.updateVerseModel()
                  root.loadSelectedVerse()
                }
              }

              ComboBox {
                id: verseCombo
                Layout.preferredWidth: Style.space(100)
                onActivated: function(index) {
                  root.selectedVerseIndex = index
                  root.loadSelectedVerse()
                }
              }

              Button {
                text: "◀"
                onClicked: root.prevVerse()
              }

              Button {
                text: "▶"
                onClicked: root.nextVerse()
              }
            }

            // Scrollable Verse Details
            ScrollView {
              Layout.fillWidth: true
              Layout.fillHeight: true
              clip: true
              contentWidth: availableWidth

              ColumnLayout {
                width: parent.width
                spacing: Style.space(10)

                // Reference Badges
                RowLayout {
                  Layout.fillWidth: true
                  spacing: Style.space(6)

                  Rectangle {
                    color: "#B45309"
                    radius: 4
                    implicitWidth: refText.implicitWidth + 12
                    implicitHeight: 22
                    Text {
                      id: refText
                      anchors.centerIn: parent
                      text: root.currentVerse ? root.currentVerse.reference : "ŚB 1.1.1"
                      color: "#FEF3C7"
                      font.pixelSize: 11
                      font.bold: true
                    }
                  }

                  Rectangle {
                    color: "#1E293B"
                    radius: 4
                    implicitWidth: speakerText.implicitWidth + 12
                    implicitHeight: 22
                    Text {
                      id: speakerText
                      anchors.centerIn: parent
                      text: root.currentVerse ? "Speaker: " + root.currentVerse.speaker + " (" + root.currentVerse.speaker_hindi + ")" : ""
                      color: "#CBD5E1"
                      font.pixelSize: 11
                    }
                  }
                }

                // 1. Sanskrit Devanagari Box
                Rectangle {
                  Layout.fillWidth: true
                  color: "#1B1C26"
                  radius: 6
                  border.color: "#303245"
                  border.width: 1
                  implicitHeight: devCol.implicitHeight + Style.space(16)

                  ColumnLayout {
                    id: devCol
                    anchors.fill: parent
                    anchors.margins: Style.space(8)
                    spacing: 4

                    Text {
                      text: "संस्कृत मूल श्लोक"
                      color: "#F59E0B"
                      font.pixelSize: 11
                      font.bold: true
                    }
                    Text {
                      Layout.fillWidth: true
                      text: root.currentVerse ? root.currentVerse.devanagari : ""
                      color: "#FDE68A"
                      font.pixelSize: 15
                      lineHeight: 1.4
                      wrapMode: Text.WordWrap
                    }
                    Text {
                      Layout.fillWidth: true
                      text: root.currentVerse ? root.currentVerse.verse_text : ""
                      color: "#94A3B8"
                      font.pixelSize: 12
                      font.italic: true
                      wrapMode: Text.WordWrap
                    }
                  }
                }

                // 2. सरल लिप्यंतरण (Easy Pronunciation)
                Rectangle {
                  Layout.fillWidth: true
                  color: "#19202E"
                  radius: 6
                  border.color: "#25344D"
                  border.width: 1
                  implicitHeight: saralCol.implicitHeight + Style.space(16)

                  ColumnLayout {
                    id: saralCol
                    anchors.fill: parent
                    anchors.margins: Style.space(8)
                    spacing: 4

                    Text {
                      text: "सरल लिप्यंतरण (Easy Pronunciation)"
                      color: "#38BDF8"
                      font.pixelSize: 11
                      font.bold: true
                    }
                    Text {
                      Layout.fillWidth: true
                      text: root.currentVerse ? root.currentVerse.saral_lipiyantaran : ""
                      color: "#E0F2FE"
                      font.pixelSize: 14
                      lineHeight: 1.4
                      wrapMode: Text.WordWrap
                    }
                  }
                }

                // 3. ELI5 (English)
                Rectangle {
                  Layout.fillWidth: true
                  color: "#18241F"
                  radius: 6
                  border.color: "#224A37"
                  border.width: 1
                  implicitHeight: eliCol.implicitHeight + Style.space(16)

                  ColumnLayout {
                    id: eliCol
                    anchors.fill: parent
                    anchors.margins: Style.space(8)
                    spacing: 6

                    Text {
                      text: "💡 ELI5 (Summary)"
                      color: "#4ADE80"
                      font.pixelSize: 11
                      font.bold: true
                    }
                    Text {
                      Layout.fillWidth: true
                      text: root.currentVerse ? root.currentVerse.eli5_english : ""
                      color: "#DCFCE7"
                      font.pixelSize: 12
                      lineHeight: 1.4
                      wrapMode: Text.WordWrap
                    }
                  }
                }

                // 4. Word-for-Word Synonyms
                Rectangle {
                  Layout.fillWidth: true
                  color: "#1A1B24"
                  radius: 6
                  border.color: "#2D2E3C"
                  border.width: 1
                  implicitHeight: synCol.implicitHeight + Style.space(16)

                  ColumnLayout {
                    id: synCol
                    anchors.fill: parent
                    anchors.margins: Style.space(8)
                    spacing: 4

                    Text {
                      text: "Synonyms"
                      color: "#A78BFA"
                      font.pixelSize: 11
                      font.bold: true
                    }
                    Text {
                      Layout.fillWidth: true
                      text: root.currentVerse ? root.currentVerse.synonyms_english : ""
                      color: "#E2E8F0"
                      font.pixelSize: 12
                      lineHeight: 1.4
                      wrapMode: Text.WordWrap
                    }
                  }
                }

                // 5. English Translation
                Rectangle {
                  Layout.fillWidth: true
                  color: "#1C1C24"
                  radius: 6
                  border.color: "#2E2F3E"
                  border.width: 1
                  implicitHeight: transCol.implicitHeight + Style.space(16)

                  ColumnLayout {
                    id: transCol
                    anchors.fill: parent
                    anchors.margins: Style.space(8)
                    spacing: 6

                    Text {
                      text: "Translation"
                      color: "#FB923C"
                      font.pixelSize: 11
                      font.bold: true
                    }
                    Text {
                      Layout.fillWidth: true
                      text: root.currentVerse ? root.currentVerse.translation_english : ""
                      color: "#F8FAFC"
                      font.pixelSize: 13
                      lineHeight: 1.4
                      wrapMode: Text.WordWrap
                    }
                  }
                }

                // 6. Purport
                Rectangle {
                  Layout.fillWidth: true
                  color: "#181920"
                  radius: 6
                  border.color: "#282935"
                  border.width: 1
                  implicitHeight: purpCol.implicitHeight + Style.space(16)

                  ColumnLayout {
                    id: purpCol
                    anchors.fill: parent
                    anchors.margins: Style.space(8)
                    spacing: 6

                    Text {
                      text: "Purport"
                      color: "#E879F9"
                      font.pixelSize: 11
                      font.bold: true
                    }
                    Text {
                      Layout.fillWidth: true
                      text: root.currentVerse ? root.currentVerse.purport_english : ""
                      color: "#F1F5F9"
                      font.pixelSize: 12
                      lineHeight: 1.4
                      wrapMode: Text.WordWrap
                    }
                  }
                }

                Item { height: 10 }
              }
            }
          }
        }
      }
    }
  }
}
