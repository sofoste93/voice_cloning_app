# Neptune 1.0.1 • Licences et voix

Ce document récapitule les composants utilisés. Il ne concède aucune licence sur le code original de Neptune. Les conditions de redistribution de Neptune restent à préciser avant publication.

- Interface : [PyQt6](https://www.riverbankcomputing.com/software/pyqt/) sous GPLv3 dans cette configuration, Qt fourni sous LGPLv3 et qasync sous BSD-2-Clause.
- Synthèse locale : coqui-tts sous MPL-2.0, PyTorch et torchaudio sous licences BSD, Transformers sous Apache-2.0, SoundFile sous BSD-3-Clause. Les bibliothèques natives ont leurs propres conditions.
- Le modèle [XTTS v2](https://huggingface.co/coqui/XTTS-v2/blob/main/LICENSE.txt) est téléchargé séparément après acceptation. La licence publique limite le modèle et ses sorties aux usages non commerciaux.
- Voix standard : edge-tts sous LGPLv3. Le texte est transmis à Microsoft. Les conditions du service et les droits sur les voix doivent être examinés séparément.
- Python embarqué : consulter LICENSE.txt dans le dossier du runtime. Les versions des dépendances sont fixées dans packaging/requirements-windows.txt du dépôt. Les métadonnées et notices fournies par les paquets installés se trouvent dans Lib/site-packages, notamment dans les dossiers .dist-info.

Utilise uniquement les voix et textes pour lesquels tu disposes des autorisations nécessaires. Identifie les extraits diffusés comme des synthèses vocales.
