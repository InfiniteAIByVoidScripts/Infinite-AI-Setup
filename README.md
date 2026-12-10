# INFINITE AI



### [⬇ DOWNLOAD THE LATEST VERSION FOR WINDOWS](https://github.com/InfiniteAIByVoidScripts/Infinite-AI-Setup/releases/latest/download/Infinite-AI-Setup.exe)

**Official website:** [infiniteaibyvoidscripts.github.io](https://infiniteaibyvoidscripts.github.io/) (guides, FAQ, troubleshooting and downloads)



**One workspace. Multiple AI models. Limitless possibilities.**

INFINITE AI, built by VOID SCRIPTS, is an all in one AI development platform designed to bring powerful AI models, coding agents, specialist skills and development tools together in one place.

Built to challenge platforms like Claude Code, INFINITE AI gives developers a powerful environment to research, plan, build, code, debug, automate and manage entire projects without constantly switching between different AI tools.

**What can INFINITE AI do?**

* **Advanced AI Coding:** Write, edit, debug, refactor and improve code with powerful AI models and coding agents.
* **Intelligent Model Selection:** Automatically select suitable AI models for different tasks, with support for compatible providers.
* **Agentic Development:** Use specialist AI agents to handle complex, multi step tasks, coordinate development work and manage entire projects.
* **Roblox Development:** Connect to Roblox Studio through supported MCP integrations and work directly with your game projects, scripts, systems and interfaces.
* **Application Recreation:** Use Reverse Engineer Anything to research applications, analyse interfaces, investigate functionality and help recreate applications or build similar alternatives.
* **AI Powered Research:** Research websites, applications, documentation, competitors, technical problems and new ideas.
* **Reference Analysis:** Analyse screenshots, images, videos and other reference materials to help understand and recreate designs and functionality.
* **Skills Marketplace:** Discover, install and manage specialist skills covering coding, game development, writing, research, design, business, automation and much more.
* **Automatic Skill Selection:** Automatically identify and use relevant installed skills, with recommendations when additional skills could improve a task.
* **Computer Control:** Allow AI to interact with your desktop, applications and development environment, including clicking, typing, navigating and carrying out supported workflows.
* **Video Understanding:** Analyse supported videos, inspect visual content and understand what is happening throughout a recording.
* **Application Development:** Research, plan and build websites, desktop applications and software projects using suitable development tools and frameworks.
* **Windows EXE Building:** Build supported Windows applications into executable files and create convenient desktop launchers.
* **Blender and 3D Development:** Use specialist tools and skills to create, modify and improve 3D models, scenes, materials and assets.
* **AI Writing and Storytelling:** Create stories, scripts, documents, reports, professional content and other written work.
* **Automation and Integrations:** Connect tools, work with APIs, automate workflows and reduce repetitive tasks.
* **Project Management:** Plan, organise, track and develop projects through structured tasks, progress tracking and AI assistance.
* **Persistent Chat Management:** Organise conversations, rename chats, delete unwanted conversations and keep your workspace organised.
* **Visual Analysis:** Work with screenshots and visual references to inspect designs, identify problems and improve results.
* **Testing and Debugging:** Identify issues, investigate errors, implement fixes and verify changes through structured testing.

**Built for more than coding**

INFINITE AI is designed for developers, creators, entrepreneurs and anyone who wants to get more done with AI.

Whether you're building Roblox games, developing applications, creating websites, designing 3D assets, researching software, writing stories, automating workflows or working on complex projects, INFINITE AI brings powerful tools and AI capabilities into one environment.

Instead of being locked into one AI model or constantly switching between platforms, you get a unified workspace with multiple models, intelligent agents, specialist skills and development tools.

**The vision**

Powerful AI shouldn't be locked behind expensive subscriptions or complicated setups.

INFINITE AI is built around one idea:

**AI should belong to everyone, not just those who can afford it.**

## Current version: 0.3.33

**What's new in 0.3.33: setup that checks before it installs**

* **No more false "installation did not finish" errors.** If Docker Desktop, Git or Node.js is already on your PC and works, INFINITE AI accepts it and installs nothing. This includes Docker Desktop installed in a custom folder.
* **Only what is missing is installed.** Something that is too old is updated only when you press Install, and INFINITE AI says why. Nothing is ever downgraded or uninstalled.
* **Clear results:** installed, already installed, restart needed, cancelled, another installation running, or what to repair. The setup window shows the real result instead of spinning.
* **Docker that will not start is explained:** a pending Windows restart, WSL 2 not set up yet, or virtualization turned off in the PC's firmware.
* **Without winget** (Windows Package Manager), the publisher's own signed installer is used. ARM64 PCs get ARM64 installers.

**Also in 0.3.32**

* **Phone Control:** type on your PC with your phone's own keyboard. It opens when you tap a text field (on iPhone, tap *Type here*) and closes when you tap elsewhere.
* **Fixed** the phone picture turning black after zooming in several times. New Zoom in, Zoom out and Fit buttons, and the picture and connection recover by themselves after an interruption.

Full release notes: [Releases](https://github.com/InfiniteAIByVoidScripts/Infinite-AI-Setup/releases).

## Install, update and uninstall

**Requirements:** Windows 10 or 11 (64-bit). WebView2 is installed automatically if missing.

* **Install:** run `Infinite-AI-Setup.exe`. It installs for your Windows user only, in `%LOCALAPPDATA%\INFINITE AI`, and does not need administrator rights for the app itself. The setup window then checks what is already on your PC and installs only what is missing: Docker Desktop (needed for the private AI gateway), Git and Node.js (used by some features). It also downloads FreeLLMAPI. Each installer comes from its publisher and is checked for the publisher's signature. Windows may ask you to approve them. Docker Desktop often needs a Windows restart the first time; INFINITE AI carries on by itself afterwards.
* **Update:** INFINITE AI checks for updates when it starts and asks before installing. You can also run the newest `Infinite-AI-Setup.exe` over an installed copy. Your settings, conversations, projects and saved key are kept.
* **Uninstall:** Windows Settings > Apps > INFINITE AI > Uninstall. Your settings and conversations are kept unless you tick the option to delete the app data. Docker Desktop, Git and Node.js are not removed.

**Verify your download (optional):** each release includes `SHA256SUMS.txt`. In PowerShell:

```powershell
Get-FileHash .\Infinite-AI-Setup.exe -Algorithm SHA256
```

The hash must match the one in `SHA256SUMS.txt` (listed under the versioned file name, e.g. `Infinite-AI_0.3.33_x64-setup.exe`; it is the same file).

**Built by VOID SCRIPTS.**

[Official website](https://infiniteaibyvoidscripts.github.io/) · [Discord](https://discord.gg/TV4QpdKA4q) · [All releases](https://github.com/InfiniteAIByVoidScripts/Infinite-AI-Setup/releases)
