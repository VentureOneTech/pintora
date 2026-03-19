# Coloring Book - App Moderno

Um app simples e moderno para visualizar e imprimir desenhos para colorir via AirPrint.

## 🎨 Características

- Interface moderna e limpa
- Navegação suave entre categorias
- Visualização de imagens com zoom e pan
- Impressão via AirPrint
- Salvar imagens na galeria
- Design responsivo para iPhone e iPad

## 📱 Como Criar o Projeto no Xcode

1. Abra o Xcode
2. Selecione **File > New > Project**
3. Escolha **iOS > App**
4. Configure:
   - **Product Name**: ColoringBook
   - **Interface**: Storyboard
   - **Language**: Swift
   - **Minimum Deployment**: iOS 12.0
5. Salve o projeto na pasta `ColoringBookNew`
6. Substitua os arquivos gerados pelos arquivos deste repositório

## 📂 Estrutura do Projeto

```
ColoringBook/
├── AppDelegate.swift
├── Views/
│   ├── ViewController.swift      # Tela principal com categorias
│   └── ImagesViewController.swift # Tela de visualização e impressão
├── Resources/                     # Coloque suas imagens/PDFs aqui
└── Info.plist
```

## 🖼️ Adicionando Imagens

1. Adicione suas imagens na pasta `Resources` do projeto
2. Nomes esperados:
   - Capas: `{categoria}_capa.pdf` ou `{categoria}_capa.jpg`
   - Imagens: `{nome}_vitrine.jpg` ou `{nome}.jpg`
3. Certifique-se de que as imagens estão incluídas no target do projeto

## 🎯 Funcionalidades

### Tela Principal (ViewController)
- Swipe esquerda/direita para navegar entre categorias
- Toque na imagem para abrir a galeria
- Indicador de página mostra a categoria atual

### Tela de Imagens (ImagesViewController)
- Swipe esquerda/direita para navegar entre imagens
- Pinch para zoom
- Pan para mover imagem com zoom
- Botão "Imprimir" para AirPrint
- Botão "Salvar" para salvar na galeria

## 🚀 Próximos Passos

1. Adicione suas imagens/PDFs ao projeto
2. Ajuste os nomes das imagens nos arrays se necessário
3. Teste no simulador ou dispositivo
4. Compile e distribua!

## 📝 Notas

- O app requer permissão de acesso à galeria de fotos
- AirPrint funciona com impressoras compatíveis na mesma rede Wi-Fi
- Suporta imagens JPG e PDF




