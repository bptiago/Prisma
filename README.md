<p align="center">
  <img src="docs/images/logo.webp" alt="Logo do Prisma" width="140" />
</p>

<h1 align="center">Prisma</h1>

<p align="center"><b>App iOS que transforma áudio em transcrição com falantes identificados e resumos estruturados.</b></p>

![Swift](https://img.shields.io/badge/Swift-F05138?style=for-the-badge&logo=swift&logoColor=white)
![iOS](https://img.shields.io/badge/iOS_26+-000000?style=for-the-badge&logo=apple&logoColor=white)
![SwiftUI](https://img.shields.io/badge/SwiftUI-0A84FF?style=for-the-badge&logo=swift&logoColor=white)
![GitHub Stars](https://img.shields.io/github/stars/bptiago/Prisma?style=for-the-badge)

Importe a gravação de uma reunião, entrevista ou aula. O Prisma transcreve o áudio, separa quem disse o quê e entrega um resumo em três blocos: sobre o que foi a conversa, os pontos de destaque e os próximos passos. O resumo passa por um algoritmo próprio de compactação de contexto. Ele reduz o texto enviado ao modelo e, com isso, o consumo de tokens.

## Telas

<p align="center">
  <img src="docs/images/summary-overview.webp" alt="Resumo da transcrição com contexto e decisões" width="260" />
  &nbsp;
  <img src="docs/images/summary-focus.webp" alt="Resumo focado em um assunto escolhido pelo usuário" width="260" />
  &nbsp;
  <img src="docs/images/transcription-search.webp" alt="Transcrição por falante com busca e player de áudio" width="260" />
</p>

## Funcionalidades

- **Transcrição com diarização.** O áudio é transcrito pela API Speech-to-Text da ElevenLabs (modelo `scribe_v2`). Cada fala vem atribuída a um falante e os eventos de áudio são marcados. Linguagem ofensiva é redigida na resposta.
- **Player e busca.** Reproduza o áudio original ao lado da transcrição e busque trechos por texto.
- **Resumo em três seções.** Gerado pela API de chat da OpenAI (`gpt-5-mini`):
  - visão geral e propósito da sessão;
  - tópicos principais, posições e tom da conversa;
  - compromissos, tarefas e pendências.
- **Resumo focado.** Informe um assunto e o Prisma cria uma seção extra só com o que a conversa diz sobre ele.
- **Chips de contexto.** Número de participantes, duração e uma palavra-chave com o tipo da conversa (por exemplo, *Sprint Review*).
- **Exportação.** Compartilhe o resumo como PDF.
- **Idioma do resumo.** Português do Brasil quando o iOS está em português. Nos demais casos, inglês.
- **Plano gratuito e Pro.** Três transcrições ou 60 minutos de áudio gratuitos. Depois disso, o paywall (RevenueCat, entitlement `Prisma Pro`) libera o uso.

## Compactação de contexto

Enviar uma transcrição longa inteira ao modelo para cada resumo custa caro e estoura o contexto. O Prisma usa um pipeline em quatro etapas, em [`OpenAIService.swift`](Scribe/Services/Generative/OpenAIService.swift):

```
Transcrição ──► 1. Chunking ──► 2. Resumo sequencial ──► 3. Consolidação ──► 4. Seções em paralelo
                (≤ 1000 chars)   (≤ 4 frases/chunk,       (8 parágrafos)      (lêem só o resumo
                                  com contexto anterior)                       consolidado)
```

1. **Chunking por sentença.** O texto é dividido em blocos de até 1000 caracteres usando o limite de sentenças do `Foundation`. Nenhuma frase é cortada ao meio.
2. **Resumo sequencial com memória.** Cada bloco vira um parágrafo de no máximo 4 frases. O resumo do bloco anterior entra no prompt como contexto, só para o modelo não repetir informação já capturada.
3. **Consolidação.** Quando há mais de 8 resumos parciais, uma única chamada os funde em exatamente 8 parágrafos, em ordem cronológica. Esse texto é o contexto compactado.
4. **Fan-out sobre o contexto compactado.** As seções (visão geral, destaques, próximos passos, foco e palavra-chave) rodam em paralelo e leem apenas os 8 parágrafos, nunca a transcrição bruta.

A transcrição completa é enviada uma única vez, na etapa 2. O resumo consolidado fica em cache no serviço, então o resumo focado e a palavra-chave reaproveitam o contexto sem refazer as etapas 1 a 3. Cada seção adicional custa o tamanho do contexto compactado, não o da transcrição.

## Arquitetura

SwiftUI com MVVM e navegação centralizada em um `Coordinator`.

```
Scribe/
├── Coordinator/    Navegação e apresentação de toasts
├── Services/
│   ├── Scribe/     Cliente ElevenLabs (speech-to-text)
│   └── Generative/ Cliente OpenAI e compactação de contexto
├── Views/
│   ├── Onboarding/
│   ├── Home/       Importação do arquivo e controle de acesso
│   └── Tabs/       Transcription (player, busca, falas) e Summary
├── Utils/          Limites de uso, exportação em PDF, leitura de chaves
└── Resources/      Tokens de design, assets e strings localizadas
```

**Dependências (Swift Package Manager):**
[MacPaw/OpenAI](https://github.com/MacPaw/OpenAI) e [RevenueCat](https://github.com/RevenueCat/purchases-ios-spm).

## Como rodar

**Pré-requisitos:** Xcode com SDK do iOS 26, uma chave de API da [ElevenLabs](https://elevenlabs.io) e uma da [OpenAI](https://platform.openai.com).

```bash
git clone git@github.com:bptiago/Prisma.git
cd Prisma
open Prisma.xcodeproj
```

Crie `Scribe/secrets.plist` com as suas chaves e adicione o arquivo ao target do app:

```xml
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>SCRIBE_API_KEY</key>
    <string>SUA_CHAVE_ELEVENLABS</string>
    <key>OPENAI_API_KEY</key>
    <string>SUA_CHAVE_OPENAI</string>
</dict>
</plist>
```

Selecione o scheme `Prisma`, escolha um simulador ou dispositivo com iOS 26 e execute. Sem `secrets.plist` o app não gera resumos: `OpenAIService` aborta com `Missing API key`.

## Limites atuais

- Aceita arquivos de 8 a 40 minutos ([`Constants.swift`](Scribe/Utils/Constants.swift)).
- A transcrição usa `language_code: "en"` fixo em [`ScribeService.swift`](Scribe/Services/Scribe/ScribeService.swift). Áudio em outro idioma precisa de ajuste nesse parâmetro.
- As chaves ficam embarcadas no app. Para distribuição pública, mova as chamadas para um backend próprio.

## Equipe

<div align="center">

<table>
  <tr>
    <td align="center" width="200">
      <a href="https://www.linkedin.com/in/bptiago/">
        <b>Tiago Prestes</b><br />
        <img src="https://img.shields.io/badge/LinkedIn-0A66C2?style=for-the-badge&logo=linkedin&logoColor=white" alt="LinkedIn de Tiago Prestes" />
      </a>
    </td>
    <td align="center" width="200">
      <a href="https://www.linkedin.com/in/muchinski-vieira-8a0697244/">
        <b>Muchinski Vieira</b><br />
        <img src="https://img.shields.io/badge/LinkedIn-0A66C2?style=for-the-badge&logo=linkedin&logoColor=white" alt="LinkedIn de Muchinski Vieira" />
      </a>
    </td>
  </tr>
</table>

</div>

