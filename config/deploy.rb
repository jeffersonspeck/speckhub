# config valid for current version and patch releases of Capistrano
lock "~> 3.19.2"

# Nome da aplicação
set :application, "graduate"

# URL do repositório Git
set :repo_url, "git@github.com:jeffersonspeck/speckhub.git"

# Diretório de deploy no servidor
set :deploy_to, "/home/jefferson/graduate"
# Records the server key on the first connection and refuses a different one afterwards.
set :ssh_options, verify_host_key: :accept_new
set :branch, 'main'

# Versão do Ruby com rbenv
set :rbenv_ruby, '3.4.13'

set :linked_dirs, fetch(:linked_dirs, []).push('log', 'tmp/pids', 'tmp/cache', 'tmp/sockets', 'vendor/bundle', 'public/system', 'public/uploads', 'config/tmp')

# Arquivos e diretórios compartilhados
set :linked_files, %w{config/database.yml .env}
set :linked_dirs, %w{log tmp/pids tmp/cache tmp/sockets public/system public/uploads config/tmp}
append :linked_files, 'config/master.key'

# Número de releases a manter no servidor
set :keep_releases, 5

set :deploy_to, "/home/jefferson/graduate"
set :puma_bind, "unix:///home/jefferson/graduate/shared/tmp/sockets/puma.sock"
set :puma_state, "/home/jefferson/graduate/shared/tmp/pids/puma.state"
set :puma_pid, "/home/jefferson/graduate/shared/tmp/pids/puma.pid"
set :puma_access_log, "/home/jefferson/graduate/shared/log/puma_access.log"
set :puma_error_log, "/home/jefferson/graduate/shared/log/puma_error.log"

namespace :deploy do
  after :publishing, :restart_puma

  task :restart_puma do
    on roles(:app) do
      execute :sudo, :systemctl, :restart, "puma_graduate_production.service"
    end
  end
end

namespace :deploy do
  after :finishing, 'whenever:update_crontab'
end

namespace :whenever do
  desc "Atualiza o crontab com os agendamentos do Whenever"
  task :update_crontab do
    on roles(:app) do
      within release_path do
        execute :bundle, "exec whenever --update-crontab #{fetch(:application)}"
      end
    end
  end
end