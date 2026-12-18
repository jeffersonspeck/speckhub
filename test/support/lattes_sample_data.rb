module LattesSampleData
  def lattes_sample_data
    {
      estrutura: { "cvdoc" => { "DADOS-GERAIS" => { "NOME-COMPLETO" => "Pessoa de Teste" }, "DATA-ATUALIZACAO" => "01122026" }.to_json },
      formacao: <<~XML,
        <formacao><FORMACAO-ACADEMICA-TITULACAO>
          <MESTRADO ANO-DE-INICIO="2024" ANO-DE-CONCLUSAO="2026" NOME-CURSO="Ciência da Computação" NOME-INSTITUICAO="Universidade Exemplo"
                    NOME-COMPLETO-DO-ORIENTADOR="Orientadora Exemplo" NOME-DO-CO-ORIENTADOR="" SEQUENCIA-FORMACAO="3" STATUS-DO-CURSO="CONCLUIDO"
                    TITULO-DA-DISSERTACAO-TESE="Uma dissertação"/>
        </FORMACAO-ACADEMICA-TITULACAO>
        <FORMACAO-COMPLEMENTAR>
          <FORMACAO-COMPLEMENTAR-CURSO-DE-CURTA-DURACAO ANO-DE-INICIO="2023" ANO-DE-CONCLUSAO="2023" CARGA-HORARIA="30" NOME-CURSO="Lógica de Programação" NOME-INSTITUICAO="Escola Online" SEQUENCIA-FORMACAO="30"/>
        </FORMACAO-COMPLEMENTAR></formacao>
      XML
      atuacoes: <<~XML,
        <atuacoes><ATUACOES-PROFISSIONAIS>
          <ATUACAO-PROFISSIONAL NOME-INSTITUICAO="Faculdade Exemplo" SEQUENCIA-ATIVIDADE="1">
            <VINCULOS ANO-INICIO="2023" MES-INICIO="03" ANO-FIM="" MES-FIM="" OUTRO-ENQUADRAMENTO-FUNCIONAL-INFORMADO="Professor" ENQUADRAMENTO-FUNCIONAL="LIVRE" OUTRAS-INFORMACOES="Aulas de banco de dados."/>
            <ATIVIDADES-DE-PARTICIPACAO-EM-PROJETO><PARTICIPACAO-EM-PROJETO>
              <PROJETO-DE-PESQUISA ANO-INICIO="2024" ANO-FIM="2024" NATUREZA="EXTENSAO" NOME-DO-PROJETO="Clínica Solidária" SEQUENCIA-PROJETO="1" SITUACAO="CONCLUIDO" DESCRICAO-DO-PROJETO="Parceria com a comunidade.">
                <EQUIPE-DO-PROJETO><INTEGRANTES-DO-PROJETO NOME-COMPLETO="Pessoa de Teste" FLAG-RESPONSAVEL="SIM"/></EQUIPE-DO-PROJETO>
              </PROJETO-DE-PESQUISA>
            </PARTICIPACAO-EM-PROJETO></ATIVIDADES-DE-PARTICIPACAO-EM-PROJETO>
          </ATUACAO-PROFISSIONAL>
        </ATUACOES-PROFISSIONAIS></atuacoes>
      XML
      premios: '<PREMIOS-TITULOS><PREMIO-TITULO ANO-DA-PREMIACAO="2025" NOME-DA-ENTIDADE-PROMOTORA="Ontobras" NOME-DO-PREMIO-OU-TITULO="Menção honrosa"/></PREMIOS-TITULOS>',
      bancas: [{ "seqProducao" => 13, "tituloProducao" => "Automação de escritórios contábeis", "anoProducao" => "2024", "tipoBanca" => "Participação em bancas de trabalhos de conclusão",
                 "tipoProducao" => "Graduação", "nomeOrientado" => "Aluno Um; Aluna Dois", "nomeInstituicaoTese" => "Faculdade Exemplo", "curso" => "Ciências Contábeis",
                 "coautores" => [{ "nomeCitacaoBibliografica" => "SILVA, A." }] }],
      eventos: [{ "seqProducao" => 35, "tituloProducao" => "Mesas Temáticas do EduComp", "anoProducao" => "2026", "tipoEvento" => "Organização", "tipoProducao" => "Congresso",
                  "instituicaoPromotora" => "Universidade Federal", "localEvento" => "UFMS", "cidadeEvento" => "Campo Grande, MS", "complementos" => {} }],
      orientacoes: [{ "seqProducao" => 11, "tituloProducao" => "Recrutamento em pequenas empresas", "anoProducao" => "2024", "tipoProducao" => "Trabalho de conclusão de curso de graduação",
                      "tipoOrientacao" => "Concluída", "nomeOrientado" => "Estudante Três", "nomeInstituicaoTese" => "Faculdade Exemplo", "curso" => "Administração" }],
      producoes: [{ "seqProducao" => 32, "tituloProducao" => "The use of the iStar Framework for modeling tax compliance programs", "anoProducao" => "2026",
                    "tipoProducao" => "Produção Bibliográfica", "subTipoproducao" => "Trabalhos publicados em anais de congressos", "producaoNomeTipo" => "Completo",
                    "urlProducao" => "10.5753/cibse.2026.1", "nomeEvento" => "Congresso Ibero-Americano em Engenharia de Software",
                    "coautores" => [{ "nomeCitacaoBibliografica" => "TESTE, P." }, { "nomeCitacaoBibliografica" => "ANDRADE, S." }],
                    "complementos" => { "homepage" => "https://sol.sbc.org.br/artigo" } }]
    }
  end
end
