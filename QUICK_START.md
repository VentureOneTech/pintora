# 🚀 Início Rápido - Criar e Rodar o Projeto

## Método Rápido (Recomendado)

Como criar um projeto Xcode completo via linha de comando é complexo, siga estes passos:

### 1. Criar Projeto no Xcode (2 minutos)

1. **Xcode já está aberto** (acabamos de abrir)
2. **File > New > Project** (⌘+Shift+N)
3. Selecione **iOS > App**
4. Configure:
   - **Product Name**: `ColoringBook`
   - **Team**: Seu time
   - **Organization Identifier**: `com.seunome`
   - **Interface**: **Storyboard** ⚠️ IMPORTANTE
   - **Language**: **Swift**
   - **Storage**: None
5. **Next** → Escolha a pasta `ColoringBookNew` → **Create**

### 2. Substituir Arquivos (1 minuto)

1. **Delete** o `ViewController.swift` gerado automaticamente
2. **Arraste** os arquivos da pasta `ColoringBook/` para o projeto:
   - `AppDelegate.swift` (substitua o existente)
   - Pasta `Views/` completa
   - `Info.plist` (substitua o existente)
3. Quando perguntar, marque **"Copy items if needed"** e **"Add to target: ColoringBook"**

### 3. Configurar Storyboard (3 minutos)

Siga o guia em `SETUP.md` seção "Criar Storyboard"

### 4. Compilar e Rodar (1 minuto)

1. Selecione um simulador (ex: iPhone 15)
2. **⌘+R** ou clique no botão ▶️
3. O app vai compilar e abrir no simulador!

---

## ⚡ Comando Rápido (Após criar o projeto)

Depois de criar o projeto no Xcode, você pode usar:

```bash
cd "/Users/diamand/Desktop/Minhas Apps/ColoringBookNew"
xcodebuild -project ColoringBook.xcodeproj -scheme ColoringBook -sdk iphonesimulator -destination 'platform=iOS Simulator,name=iPhone 15' build
```

E para abrir no simulador:
```bash
xcrun simctl boot "iPhone 15" 2>/dev/null || true
open -a Simulator
```

---

**Nota**: Infelizmente não posso criar um projeto Xcode completo via linha de comando automaticamente, mas seguindo os passos acima você terá o projeto rodando em menos de 10 minutos! 🎉




