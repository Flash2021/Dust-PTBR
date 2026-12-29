# Compila DustBorda.dll (saida/borda/) e, com -todas, também as ferramentas (ferramentas/). Git Bash.
cd "$(dirname "$0")/.."
CSC=/c/Windows/Microsoft.NET/Framework/v4.0.30319/csc.exe
X='C:\Windows\Microsoft.NET\assembly\GAC_32'; V='v4.0_4.0.0.0__842cf8be1de50553'
XNA="-r:$X\\Microsoft.Xna.Framework\\$V\\Microsoft.Xna.Framework.dll -r:$X\\Microsoft.Xna.Framework.Game\\$V\\Microsoft.Xna.Framework.Game.dll -r:$X\\Microsoft.Xna.Framework.Graphics\\$V\\Microsoft.Xna.Framework.Graphics.dll"
mkdir -p saida/borda
MSYS_NO_PATHCONV=1 $CSC -nologo -optimize -platform:x86 -target:library $XNA -out:saida\\borda\\DustBorda.dll scripts\\DustBorda.cs || exit 1
if [ "$1" = -todas ]; then
  MSYS_NO_PATHCONV=1 $CSC -nologo -optimize -platform:x86 -r:ferramentas\\dnlib.dll -out:ferramentas\\borda_patch.exe scripts\\borda_patch.cs
  MSYS_NO_PATHCONV=1 $CSC -nologo -optimize -platform:x86 -r:ferramentas\\dnlib.dll -out:ferramentas\\resx.exe scripts\\resx.cs
  MSYS_NO_PATHCONV=1 $CSC -nologo -optimize -platform:x86 $XNA -r:System.Windows.Forms.dll -r:System.Drawing.dll -out:ferramentas\\xnbfont.exe scripts\\xnbfont.cs
fi
echo ok
