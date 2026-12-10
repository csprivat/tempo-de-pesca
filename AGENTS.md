# Orientações do projeto Tempo de Pesca

## Documentação obrigatória em cada commit

Por decisão de Cristian em 15/11/2026, antes de cada commit:

- Revisar a documentação do jogo em `docs/obsidian` à luz das alterações propostas.
- Atualizar as notas afetadas e o histórico de decisões/mudanças no mesmo commit. Se nenhuma descrição funcional mudar, registrar no histórico o escopo revisado e o motivo.
- Registrar apenas verificações realmente executadas, seus resultados e limitações. Distinguir código atual de pacote Windows já distribuído.
- Preservar as notas de `Histórico documental` como registros históricos.
- Não incluir senhas, tokens, caches, resultados locais de testes ou artes experimentais sem uso.

A revisão documental integra a preparação do commit; não autoriza publicar, enviar ao GitHub ou gerar pacotes além do solicitado pelo usuário.

## Branches, revisão e ambiente

- Trabalhe em uma branch de tarefa. Use uma worktree separada quando houver mudanças independentes no diretório principal.
- Envie a branch e abra uma pull request. Cristian revisa as mudanças antes de integrar pelo GitHub. Publicações do Windows identificam o commit integrado na main com a referência de entrega.
- Instale as verificações locais com `python tools/git-hooks/install.py`. Use o gerenciador de credenciais do Git para autenticação e GitHub Actions Secrets apenas quando um workflow precisar de um segredo. Preserve as permissões mínimas e reserve integrações e publicações para revisão humana.
- Execute testes do Godot com perfil de partida isolado em .validation. Para ferramentas ou código de procedência incerta, use ambiente isolado sem credenciais e sem acesso de escrita ao projeto principal.
