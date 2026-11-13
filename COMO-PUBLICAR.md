# Hugo Lives Cup no Supabase + GitHub Pages

A página fica no **GitHub Pages** (grátis) e os dados ficam no **Supabase**. Qualquer pessoa pode abrir o link, ver tudo ao vivo e inscrever o próprio time. Só você, logado como organizador, mexe no campeonato.

Arquivos desta pasta:
- `index.html`: o site
- `config.js`: onde você cola o endereço e a chave do Supabase
- `supabase.sql`: cria as tabelas e as regras de segurança

---

## Antes de tudo: salve o backup do campeonato atual

1. Abra a versão atual no Claude e vá em **Organizar → Backup → Baixar backup (.json)**.
2. Guarde o arquivo. No passo 6 você importa ele no site novo.

## 1. Criar o projeto no Supabase

1. Entre em https://supabase.com/dashboard (login com o GitHub).
2. Clique em **New project**, dê o nome `hugo-lives-cup`, crie uma senha do banco (guarde-a) e escolha a região **South America (São Paulo)**.
3. Espere o projeto terminar de criar (1 a 2 minutos).

## 2. Criar as tabelas

1. No menu da esquerda, abra o **SQL Editor** e clique em **New query**.
2. Cole todo o conteúdo do arquivo `supabase.sql` e clique em **Run**. A mensagem esperada é "Success. No rows returned".

## 3. Ligar o login anônimo (para os jogadores)

1. Vá em **Authentication → Sign In / Providers** (em versões mais antigas: **Authentication → Providers**).
2. Ative a opção **Allow anonymous sign-ins** e salve.

Com isso, cada jogador ganha um login invisível guardado no navegador dele, e só ele consegue editar o próprio time.

## 4. Criar o seu usuário de organizador

1. Vá em **Authentication → Users → Add user → Create new user**.
2. Coloque o seu e-mail e uma senha, marque **Auto Confirm User** e crie o usuário.
3. Volte ao **SQL Editor** e rode esta linha, com o seu e-mail no lugar:

```sql
insert into public.admins (user_id) select id from auth.users where email = 'SEU_EMAIL_AQUI';
```

## 5. Preencher o config.js

1. No Supabase, abra **Project Settings → API** (ou o botão **Connect** no topo).
2. Copie a **Project URL** e a chave **anon public**.
3. Abra o `config.js` e cole cada uma no lugar do texto `COLE_AQUI...`.

A chave anon pode ficar pública, porque é ela que todo navegador usa. Quem decide o que cada pessoa pode fazer são as regras do `supabase.sql`. **Nunca** coloque a chave `service_role` no site.

## 6. Publicar no GitHub Pages

1. Em https://github.com/new crie um repositório **público** chamado `hugo-lives-cup`.
2. Na página do repositório, clique em **Add file → Upload files** e envie o `index.html` e o `config.js`. Depois clique em **Commit changes**.
3. Vá em **Settings → Pages**. Em **Source**, escolha **Deploy from a branch**, depois a branch **main** e a pasta **/ (root)**, e salve.
4. Em 1 ou 2 minutos o site aparece em `https://SEU-USUARIO.github.io/hugo-lives-cup/`.
5. Abra o site, clique em **Área do organizador** no fim da página e entre com o e-mail e a senha do passo 4.
6. Vá em **Organizar → Backup → Importar backup** e escolha o arquivo `.json` que você baixou no começo.

## 7. Liberar o endereço do site no Supabase

Em **Authentication → URL Configuration**, coloque o endereço do GitHub Pages em **Site URL**.

---

## Dia a dia

- **Jogadores:** abrem o link, vão em **Inscrever time**, preenchem e pronto. Para editar depois, usam o mesmo celular ou computador.
- **Você:** clica em **Área do organizador**, entra, e usa a aba **Organizar** para encerrar as inscrições, sortear, lançar resultados e mais.
- **Atualizar o site:** envie o `index.html` novo pelo **Add file → Upload files** do repositório. Os dados não mudam, porque ficam no Supabase.

## Se der problema

- **A página mostra "Modo local":** o `config.js` não foi enviado ou ainda está com `COLE_AQUI`.
- **Você entra mas não aparece a aba Organizar:** a linha do passo 4 não foi rodada, ou foi rodada com outro e-mail.
- **Jogador não consegue inscrever:** confira o passo 3 e veja se as inscrições estão abertas em Organizar.
- **Plano grátis do Supabase:** o projeto pausa depois de 7 dias sem nenhum acesso. Para reativar, basta clicar em **Restore** no painel.
