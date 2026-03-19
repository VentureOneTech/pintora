# 🚀 Guia de Configuração Rápida

## Passo a Passo para Criar o Projeto

### 1. Criar Projeto no Xcode

1. Abra o **Xcode**
2. **File > New > Project** (ou ⌘+Shift+N)
3. Selecione **iOS > App**
4. Preencha:
   - **Product Name**: `ColoringBook`
   - **Team**: Seu time (ou None)
   - **Organization Identifier**: `com.seunome` (exemplo)
   - **Interface**: **Storyboard**
   - **Language**: **Swift**
   - **Storage**: **None** (ou Core Data se quiser salvar preferências)
   - **Include Tests**: ✅ (opcional)
5. **Next** e salve na pasta `ColoringBookNew`

### 2. Configurar Deployment Target

1. Selecione o projeto no navegador
2. Na aba **General**, em **Deployment Info**:
   - **iOS**: `12.0` ou superior

### 3. Adicionar Arquivos

1. **Delete** os arquivos gerados automaticamente:
   - `ViewController.swift` (se existir)
   - `SceneDelegate.swift` (se existir)

2. **Adicione** os arquivos deste repositório:
   - Arraste `AppDelegate.swift` para o projeto
   - Arraste a pasta `Views/` para o projeto
   - Arraste `Info.plist` (substitua o existente)

### 4. Criar Storyboard

#### Main.storyboard

1. Abra `Main.storyboard`
2. Delete a View Controller padrão
3. Adicione um **Navigation Controller**:
   - Arraste do Object Library
   - Selecione e marque **Is Initial View Controller**
4. Delete a Table View Controller que vem com o Navigation Controller
5. Adicione uma **View Controller**:
   - Conecte como **root view controller** do Navigation Controller
   - No **Identity Inspector**, defina **Custom Class** como `ViewController`
   - No **Attributes Inspector**, defina **Storyboard ID** como `mainVC`

6. Adicione outra **View Controller**:
   - No **Identity Inspector**, defina **Custom Class** como `ImagesViewController`
   - No **Attributes Inspector**, defina **Storyboard ID** como `imagesVC`

7. Crie um **Segue**:
   - Control+Drag do `ViewController` para o `ImagesViewController`
   - Escolha **Show** (push)
   - Selecione o segue e no **Attributes Inspector**, defina **Identifier** como `showImages`

### 5. Configurar ViewController no Storyboard

No `ViewController`:

1. Adicione uma **View** para o background (opcional, o código cria programaticamente)
2. O código cria todos os elementos programaticamente, então você pode deixar a view vazia

### 6. Configurar ImagesViewController no Storyboard

No `ImagesViewController`:

1. Adicione os seguintes elementos e conecte como **@IBOutlet**:

   **ImageView**:
   - Arraste um **Image View**
   - Constraints: Top (100), Leading (20), Trailing (-20), Bottom (-200)
   - Conecte como `imageView`

   **Label** (para página):
   - Arraste um **Label**
   - Constraints: Top (60), Center X
   - Conecte como `pageLabel`

   **Button** (Imprimir):
   - Arraste um **Button**
   - Constraints: Bottom (-100), Leading (40), Width (120), Height (50)
   - Título: "Imprimir"
   - Conecte como `printButton`

   **Button** (Salvar):
   - Arraste um **Button**
   - Constraints: Bottom (-100), Trailing (-40), Width (120), Height (50)
   - Título: "Salvar"
   - Conecte como `saveButton`

### 7. Adicionar Imagens

1. Crie uma pasta `Resources` no projeto (ou use Assets.xcassets)
2. Adicione suas imagens:
   - Capas: `florals_capa.pdf`, `geometricals_capa.pdf`, etc.
   - Imagens: `acp_006_vitrine.jpg`, `acp_011_vitrine.jpg`, etc.
3. Certifique-se de marcar **"Add to target: ColoringBook"**

### 8. Configurar Info.plist

1. Abra `Info.plist`
2. Adicione a chave `NSPhotoLibraryAddUsageDescription` (já está no arquivo fornecido)
3. Verifique se `UIMainStoryboardFile` está definido como `Main`

### 9. Build e Run!

1. Selecione um simulador ou dispositivo
2. **⌘+R** para compilar e rodar
3. Teste a navegação e impressão!

## 🎨 Personalização

### Cores
- Edite as cores nos arquivos Swift (systemBlue, systemGreen, etc.)
- Ou crie um arquivo de cores customizado

### Animações
- Ajuste `duration` e `damping` nas funções `UIView.animate`

### Layout
- Modifique os constraints no storyboard
- Ou ajuste programaticamente no código

## ⚠️ Troubleshooting

**Erro: "Cannot find 'ViewController' in scope"**
- Verifique se o Custom Class está definido no Storyboard

**Erro: "Segue identifier not found"**
- Verifique se o identifier do segue está como `showImages`

**Imagens não aparecem**
- Verifique se os nomes das imagens estão corretos
- Verifique se as imagens estão incluídas no target
- Verifique o console para erros de carregamento

**AirPrint não funciona**
- Certifique-se de que a impressora está na mesma rede Wi-Fi
- Verifique se a impressora suporta AirPrint

## 📱 Testando

1. **Simulador**: Funciona para navegação, mas AirPrint precisa de dispositivo real
2. **Dispositivo Real**: Conecte via cabo e selecione no Xcode
3. **TestFlight**: Para distribuir para beta testers

---

**Pronto!** Seu app está configurado e pronto para uso! 🎉




