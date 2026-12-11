from argparse import ArgumentParser
from getpass import getpass

from sqlalchemy import delete, select

from ..models import CredencialUsuario, SessaoUsuario, Usuario
from ..settings.config import open_session
from .security import hash_password, normalize_document


def main() -> None:
    parser = ArgumentParser(description="Define a senha de um usuário cadastrado do piloto.")
    parser.add_argument("cpf_cnpj")
    args = parser.parse_args()
    document = normalize_document(args.cpf_cnpj)

    with open_session() as session, session.begin():
        user = session.scalar(
            select(Usuario).where(Usuario.cpf_cnpj == document).with_for_update()
        )
        if user is None:
            parser.exit(1, "Usuário do piloto não encontrado.\n")
        password = getpass("Senha (mínimo de 12 caracteres): ")
        if not 12 <= len(password) <= 256 or password != getpass("Confirme a senha: "):
            parser.exit(1, "Use de 12 a 256 caracteres e confirme a senha.\n")
        session.merge(CredencialUsuario(usuario_id=user.id, senha_hash=hash_password(password)))
        session.execute(delete(SessaoUsuario).where(SessaoUsuario.usuario_id == user.id))
    print("Credencial atualizada.")


if __name__ == "__main__":
    main()
