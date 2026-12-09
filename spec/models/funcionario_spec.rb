require 'rails_helper'
require 'debug'

RSpec.describe Funcionario, type: :model do
    let(:empresa) { create(:empresa) }
    let(:funcionario) { create(:funcionario, empresa: empresa) }
    

    describe "#Precisa de CNH?" do
        it "Deve exigir CNH para registrar o Colaborador se o cargo do funcionário for do tipo condutor" do
            _funcionario = create(:funcionario, empresa: empresa, tipo_cargo: :condutor) 
            expect(_funcionario.precisa_de_cnh?).to be true
        end

        it "Não Deve exigir CNH se o funcionário não tiver cargo de condutor" do
            _funcionario = create(:funcionario, empresa: empresa, tipo_cargo: :medico)
            expect(_funcionario.precisa_de_cnh?).to be false
        end
    end

    describe "#Cargos" do
        it "Não pode ter cargos duplicados" do
            cargo = funcionario.cargos.first
            expect {
                funcionario.cargos << cargo
            }.to raise_error(ActiveRecord::RecordInvalid, /Cargo já está associado ao colaborador./)
        end

        it "Deve permitir múltiplos cargos diferentes" do
            medico = create(:cargo, :medico)
            funcionario.cargos << medico
            expect(funcionario.cargos.count).to eq(2)
        end

        it "Deve permitir remover um cargo" do
            medico = create(:cargo, :medico)
            funcionario.cargos << medico
            expect(funcionario.cargos.count).to eq(2)

            funcionario.cargos.destroy(medico)
            expect(funcionario.cargos.count).to eq(1)
        end

        it "Não deve permitir registrar um funcionário com mais de dois cargos" do
            _funcionario = create(:funcionario, empresa: empresa, tipo_cargo: :medico)
            cargo2 = create(:cargo, :enfermeiro)
            funcionario.cargos << cargo2
            expect(funcionario.cargos.count).to eq(2)
            
            expect {
                cargo3 = create(:cargo, :condutor_socorrista)
                funcionario.cargos << cargo3
            }.to raise_error(ActiveRecord::RecordInvalid, /Não é permitido ter mais de dois cargos./)
        end

        it "Não deve permitir registrar um funcionário com cargo inválido" do
            expect {
                funcionario.cargos << "cargo_invalido"
            }.to raise_error(ActiveRecord::AssociationTypeMismatch)
        end
    end
end