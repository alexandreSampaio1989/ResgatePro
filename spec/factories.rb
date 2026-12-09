FactoryBot.define do
  factory :cargo, class: "Cargo" do
    sequence(:nm_cargo) { |n| "Cargo #{n}" }
    tipo_cargo { "administrativo" }

    trait :medico do
      sequence(:nm_cargo) { |n| "Medico #{n}" }
      tipo_cargo { "medico" }
    end

    trait :enfermeiro do
      sequence(:nm_cargo) { |n| "Enfermeiro #{n}" }
      tipo_cargo { "enfermeiro" }
    end

    trait :condutor do
      sequence(:nm_cargo) { |n| "Condutor #{n}" }
      tipo_cargo { "condutor" }
    end

    trait :condutor_socorrista do
      sequence(:nm_cargo) { |n| "Condutor Socorrista #{n}" }
      tipo_cargo { "condutor_socorrista" }
    end

    trait :technico_enfermagem do
      sequence(:nm_cargo) { |n| "Técnico de Enfermagem #{n}" }
      tipo_cargo { "technico_enfermagem" }
    end
  end

  factory :empresa, class: "Empresa" do
    sequence(:nm_empresa) { Faker::Company.unique.name }
    sequence(:cnpj) { Faker::Company.brazilian_company_number(formatted: true) }
    ativa { true }
  end

  factory :viatura, class: "Viatura" do
    sequence(:numero) { "V-01" }
    descricao_viatura { "UTI Móvel" }
    tipo_viatura { "Ambulância" }
    sequence(:placa) { Faker::Vehicle.license_plate }
  end

  factory :funcionario, class: "Funcionario" do
    association :empresa
    sequence(:nm_funcionario) { Faker::Name.name }
    cpf { Faker::IdNumber.brazilian_citizen_number(formatted: true) }
    status { true }
    dt_admissao { 5.year.ago }

    transient do
      tipo_cargo { :administrativo }
    end

    after(:create) do |funcionario, evaluator|
      if funcionario.cargos.empty?
        cargo = Cargo.find_or_create_by!(tipo_cargo: evaluator.tipo_cargo) do |c|
          c.nm_cargo = "#{evaluator.tipo_cargo.to_s.humanize}"
        end
        funcionario.cargos << cargo
      end
    end
  end

  factory :equipe, class: "Equipe" do
    association :empresa
    association :viatura
    sequence(:nm_equipe) { |n| "Equipe #{n}" }
    fora_de_operacao { false }
  end
end