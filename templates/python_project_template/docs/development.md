# Development

Run setup and checks from Windows PowerShell:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\setup.ps1
powershell -ExecutionPolicy Bypass -File .\scripts\check.ps1
```

`-ExecutionPolicy Bypass` applies to that process only. Do not change the user or machine ExecutionPolicy. Dependencies are managed with uv, `.venv` is project-local, and `uv.lock` is committed.
