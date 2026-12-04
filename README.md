# biblex
Bible Lexicon is designed to work with greek and hebrew lexicons. 
This small program uses word to calculate three ciphers and look the numbers up in two lexicons.

## Install

Download `Biblex-Setup-<version>.exe` from the releases page and run it. It needs no
administrator rights, adds Biblex to the Start menu (and the desktop if you tick it), and
**the Greek and Hebrew lexicons come with it** - Biblex opens straight into working lookups.
Settings are kept in `Documents\Biblex`, which an update or uninstall leaves alone.

To use other lexicon folders, choose them under Edit > Settings; your choice takes
precedence over the bundled copy.

## Building from source

The lexicons are not in this repository. `packaging\Build-Installer.ps1` fetches
`greek.zip` and `hebrew.zip` from the v0.1.3 release and bundles them. A source build
without them asks for the two lexicon folders on its first start; the zips can be
downloaded from the v0.1.3 release and unpacked anywhere.
