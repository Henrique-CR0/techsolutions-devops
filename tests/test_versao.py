import pathlib
import unittest

class TestVersaoApp(unittest.TestCase):
    def test_marcador_versao_corresponde_ao_arquivo_version(self):
        raiz = pathlib.Path(__file__).resolve().parent.parent
        versao = (raiz / "VERSION").read_text(encoding="utf-8").strip()
        html = (raiz / "app" / "index.html").read_text(encoding="utf-8")
        self.assertIn(f"<p>versao={versao}</p>", html)

if __name__ == "__main__":
    unittest.main()
