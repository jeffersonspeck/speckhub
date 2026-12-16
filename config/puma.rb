# config/puma.rb

# Configuração padrão
threads_count = ENV.fetch("RAILS_MAX_THREADS") { 5 }
threads threads_count, threads_count

# Define o ambiente atual
rails_env = ENV.fetch("RAILS_ENV") { "development" }
environment rails_env

# Configurações específicas para cada ambiente
if rails_env == "production"
  workers ENV.fetch("WEB_CONCURRENCY") { 2 }
  preload_app!
  
  bind "unix://#{File.expand_path("tmp/sockets/puma.sock", __dir__)}"  # Usando socket em produção
  pidfile ENV.fetch("PIDFILE") { "tmp/pids/puma.pid" }
  state_path ENV.fetch("STATEFILE") { "tmp/pids/puma.state" }

  stdout_redirect "log/puma.stdout.log", "log/puma.stderr.log", true

  on_worker_boot do
    ActiveRecord::Base.establish_connection if defined?(ActiveRecord)
  end

else
  # Configurações para ambiente de desenvolvimento
  port ENV.fetch("PORT") { 3000 }
  plugin :tmp_restart  # Permite reiniciar o servidor com `rails restart`
end