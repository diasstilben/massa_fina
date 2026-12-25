"""Roda a Godot em outra area de trabalho do Windows, que nunca aparece na tela.
Uso: python invisivel.py <godot.exe> <projeto> <script.gd> <log> [mais argumentos da Godot]"""
import ctypes
import subprocess
import sys
from ctypes import wintypes as w

u = ctypes.WinDLL("user32", use_last_error=True)
k = ctypes.WinDLL("kernel32", use_last_error=True)


class SI(ctypes.Structure):
    _fields_ = [("cb", w.DWORD), ("r", w.LPWSTR), ("lpDesktop", w.LPWSTR), ("lpTitle", w.LPWSTR)] + \
               [(n, w.DWORD) for n in ("x", "y", "xs", "ys", "xc", "yc", "fill", "flags")] + \
               [("show", w.WORD), ("cb2", w.WORD), ("r2", ctypes.c_void_p), ("i", w.HANDLE), ("o", w.HANDLE), ("e", w.HANDLE)]


class PI(ctypes.Structure):
    _fields_ = [("proc", w.HANDLE), ("thread", w.HANDLE), ("pid", w.DWORD), ("tid", w.DWORD)]


u.CreateDesktopW.restype = w.HANDLE
u.CreateDesktopW.argtypes = [w.LPCWSTR, w.LPCWSTR, ctypes.c_void_p, w.DWORD, w.DWORD, ctypes.c_void_p]
u.CloseDesktop.argtypes = [w.HANDLE]
k.CreateProcessW.argtypes = [w.LPCWSTR, w.LPWSTR, ctypes.c_void_p, ctypes.c_void_p, w.BOOL, w.DWORD, ctypes.c_void_p, w.LPCWSTR, ctypes.POINTER(SI), ctypes.POINTER(PI)]
k.WaitForSingleObject.argtypes = [w.HANDLE, w.DWORD]
k.TerminateProcess.argtypes = [w.HANDLE, w.UINT]
k.GetExitCodeProcess.argtypes = [w.HANDLE, ctypes.POINTER(w.DWORD)]

godot, projeto, script, log, *mais = sys.argv[1:]
desk = u.CreateDesktopW("massafina_prints", None, None, 0, 0x10000000, None)
if not desk:
    sys.exit(f"nao criou a area de trabalho: {ctypes.get_last_error()}")
si = SI(cb=ctypes.sizeof(SI), lpDesktop="massafina_prints")
pi = PI()
cmd = ctypes.create_unicode_buffer(subprocess.list2cmdline([godot, "--audio-driver", "Dummy", "--path", projeto, "--log-file", log, "-s", script, *mais]))
if not k.CreateProcessW(None, cmd, None, None, False, 0x08000000, None, None, ctypes.byref(si), ctypes.byref(pi)):
    sys.exit(f"nao abriu: {ctypes.get_last_error()}")
if k.WaitForSingleObject(pi.proc, 75000) != 0:
    k.TerminateProcess(pi.proc, 1)
    print("demorou demais, encerrado")
cod = w.DWORD()
k.GetExitCodeProcess(pi.proc, ctypes.byref(cod))
u.CloseDesktop(desk)
print("saida:", cod.value)
