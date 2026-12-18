default_curriculum_item_types = [
  { code: "external_certificate", name: "Certificado externo", position: 0 },
  { code: "system_certificate", name: "Certificado do Speck Hub", position: 1 },
  { code: "event", name: "Evento", position: 2 },
  { code: "course", name: "Curso", position: 3 },
  { code: "education", name: "Formação acadêmica", position: 4 },
  { code: "experience", name: "Experiência", position: 5 },
  { code: "award", name: "Prêmio ou reconhecimento", position: 6 },
  { code: "publication", name: "Publicação", position: 7 },
  { code: "other", name: "Outro", position: 8 },
  { code: "examining_board", name: "Participação em banca", position: 9 },
  { code: "supervision", name: "Orientação", position: 10 }
]

default_curriculum_item_types.each do |attributes|
  item_type = CurriculumItemType.find_or_initialize_by(code: attributes[:code])
  next unless item_type.new_record?

  item_type.assign_attributes(attributes.merge(active: true))
  item_type.save!
end
