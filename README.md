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

## Current version: 0.3.25

**What's new**

* **Rate limits no longer stop your work.** When a model hits its rate limit, INFINITE AI waits out the provider's cooldown and tries again. After 3 rate limits in a row it switches to another eligible model and carries on with the same task.
* **Tasks are kept, not lost.** If every eligible model is at its limit, the task pauses and says when it can continue, then continues on its own. Agent runs resume from their last step, also after INFINITE AI restarts.
* **Retry always sends the request**, even while models are cooling down, and never sends your message twice.
* **Model profiles:** Infinite Max (the strongest ready model), Infinite Pro (picks the right model for each task) and Infinite Fast (the quickest ready model).
* **Settings > Model recovery:** turn failover on or off, choose how many rate limits come before a switch, pick the eligible fallback models and turn automatic continuation on or off. Everything is on by default.

**Also in 0.3.24**

* **Skills Marketplace community is live.** You can vote on, review, nominate, report and submit skills. Browsing and installing need no account. Community actions need a signed-in account with a confirmed e-mail address.
* **250 skills:** 150 Official skills verified by VOID SCRIPTS and 100 Community skills.
* **Checked results:** tasks in Roblox Studio, Blender and project files are read back after they run, so INFINITE AI only reports a change it can confirm.
* **Roblox MCP permission settings**, including a separate switch for Studio input control (off by default).
* **Computer Control is a permission switch.** It stays OFF until you switch it on, and switching it on starts nothing. A session opens only when a task needs your desktop, shows a small top right panel with a blue outline, a blue pointer ring and a bar with Pause and Stop, and ends when the task ends, when you press Stop, when you switch it off or when you close the app.
* **Spelling fixes in the chat box:** right-click a word with a red underline to pick the correct spelling.
* **Official website:** guides, FAQ and troubleshooting at https://infiniteaibyvoidscripts.github.io/

Full release notes: [Releases](https://github.com/InfiniteAIByVoidScripts/Infinite-AI-Setup/releases).

## Install, update and uninstall

**Requirements:** Windows 10 or 11 (64-bit). WebView2 is installed automatically if missing.

* **Install:** run `Infinite-AI-Setup.exe`. It installs for your Windows user only, in `%LOCALAPPDATA%\INFINITE AI`, and does not need administrator rights for the app itself. The setup window also installs what INFINITE AI needs (Docker Desktop, Git, Node.js) and downloads FreeLLMAPI; Windows may ask you to approve those installers.
* **Update:** INFINITE AI checks for updates when it starts and asks before installing. You can also run the newest `Infinite-AI-Setup.exe` over an installed copy. Your settings, conversations, projects and saved key are kept.
* **Uninstall:** Windows Settings > Apps > INFINITE AI > Uninstall. Your settings and conversations are kept unless you tick the option to delete the app data. Docker Desktop, Git and Node.js are not removed.

**Verify your download (optional):** each release includes `SHA256SUMS.txt`. In PowerShell:

```powershell
Get-FileHash .\Infinite-AI-Setup.exe -Algorithm SHA256
```

The hash must match the one in `SHA256SUMS.txt` (listed under the versioned file name, e.g. `Infinite-AI_0.3.25_x64-setup.exe`; it is the same file).

**Built by VOID SCRIPTS.**

[Official website](https://infiniteaibyvoidscripts.github.io/) · [Discord](https://discord.gg/TV4QpdKA4q) · [All releases](https://github.com/InfiniteAIByVoidScripts/Infinite-AI-Setup/releases)
