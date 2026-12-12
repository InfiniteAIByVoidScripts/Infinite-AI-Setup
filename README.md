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

## Current version: 0.3.35

**What's new in 0.3.35**

* Updating from 0.3.33 or older now removes the old setup script that updates left behind in the INFINITE AI folder.

**What's new in 0.3.34: an installer that just installs**

* **The installer installs INFINITE AI and nothing else.** Until 0.3.33 it also downloaded and installed Docker Desktop, Git and Node.js and prepared the AI gateway before it finished, which could keep you in the installer for a long time or end with an error. Now it takes about a minute and needs no administrator rights. INFINITE AI's own setup screen then offers Docker Desktop, step by step.
* **No more silent failures.** If INFINITE AI cannot start, it tells you why, with an error code and the fix (see below). The installer checks that the installed program starts before it says it is done.
* **Diagnostic report:** Settings > System Check > Diagnostic report saves a report with your private details removed. Nothing is uploaded.
* **WebView2** (the component Windows apps use to show their window) is now included in the installer instead of being downloaded during installation.
* **Phone Control** streams much more smoothly.

Full release notes: [Releases](https://github.com/InfiniteAIByVoidScripts/Infinite-AI-Setup/releases).

## Install, update and uninstall

**Requirements:** Windows 10 or 11, 64-bit (ARM64 PCs run it under Windows' x64 emulation). About 50 MB of free space for INFINITE AI (Docker Desktop, used by the local AI gateway, needs several GB more). No administrator rights and no developer tools (Node.js, Git, PowerShell knowledge) are needed.

* **Install:** run `Infinite-AI-Setup.exe`. It installs INFINITE AI for your Windows user only, in `%LOCALAPPDATA%\INFINITE AI`, adds Microsoft's WebView2 Runtime if Windows does not have it (internet needed for that), checks that the installed program starts, and then opens INFINITE AI. That is all the installer does: it takes about a minute.
* **First start:** INFINITE AI's setup screen walks you through the AI gateway. It runs on Docker Desktop, which INFINITE AI offers to install for you (Docker Desktop asks Windows for permission and often needs one restart; INFINITE AI carries on by itself afterwards). Anything already installed and working is used as it is. Git and Node.js are optional and offered later in Settings, only if you want the features that use them.
* **Update:** INFINITE AI checks for updates when it starts and asks before installing. You can also run the newest `Infinite-AI-Setup.exe` over an installed copy. Your settings, conversations, projects and saved key are kept.
* **Uninstall:** Windows Settings > Apps > INFINITE AI > Uninstall. Your settings and conversations are kept unless you tick the option to delete the app data. Docker Desktop is not removed.

## If installation or start-up fails

**"Windows protected your PC" (SmartScreen).** INFINITE AI does not have a code-signing certificate yet, so Windows does not know the publisher. If you downloaded it from this page, select **More info**, then **Run anyway**. Your browser may also say the file "isn't commonly downloaded": choose **Keep**.

**"Smart App Control blocked an app" / "part of this app has been blocked".** Smart App Control (Windows 11) blocks every program without a trusted code signature, and it has no "run anyway" option. Until INFINITE AI is code-signed or available from the Microsoft Store, the only way is to turn Smart App Control off (Windows Security > App & browser control > Smart App Control settings > Off). That is your decision: it lowers a protection, and on some Windows versions it cannot be turned back on without resetting Windows.

**Security software removed or blocked the program.** Error codes `IAI-E201` (file missing) or `IAI-E202` (program blocked) appear in the installer. Allow INFINITE AI in your security software (check its quarantine), then run the installer again.

**INFINITE AI does not open, or shows an error code.** Every start-up problem now shows a message with a code:

| Code | Meaning | What to do |
|---|---|---|
| `IAI-E101` | Microsoft Edge WebView2 Runtime missing or broken | Install it from [Microsoft](https://go.microsoft.com/fwlink/p/?LinkId=2124703), then open INFINITE AI again |
| `IAI-E102` | INFINITE AI cannot write its data folder | Allow it in Controlled folder access / your security software |
| `IAI-E103`, `IAI-E104` | Start-up failed | Run the installer again (your data is kept); if it happens again, send us the report below |
| `IAI-E200` | Windows is older than Windows 10 | Windows 10 or 11 is required |
| `IAI-E203` | Old copy still running during installation | Close INFINITE AI completely and run the installer again |

**Send us a report.** In INFINITE AI: Settings > System Check > **Diagnostic report** saves a text file to your Downloads folder. If INFINITE AI does not open at all, open PowerShell (Start > type *PowerShell* > Enter) and paste:

```powershell
irm https://raw.githubusercontent.com/InfiniteAIByVoidScripts/Infinite-AI-Setup/main/diagnose.ps1 | iex
```

It only reads (Windows version, WebView2, Smart App Control, the installer's log) and saves `INFINITE-AI-install-check.txt` to your Desktop with your user name removed. Nothing is sent anywhere; read it, then share it on [Discord](https://discord.gg/TV4QpdKA4q) if you want help.

**Verify your download (optional):** each release includes `SHA256SUMS.txt`. In PowerShell:

```powershell
Get-FileHash .\Infinite-AI-Setup.exe -Algorithm SHA256
```

The hash must match the one in `SHA256SUMS.txt` (listed under the versioned file name, from 0.3.34 under both names; it is the same file).

**Built by VOID SCRIPTS.**

[Official website](https://infiniteaibyvoidscripts.github.io/) · [Discord](https://discord.gg/TV4QpdKA4q) · [All releases](https://github.com/InfiniteAIByVoidScripts/Infinite-AI-Setup/releases)
