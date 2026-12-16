require "test_helper"

class CertificateElementsControllerTest < ActionDispatch::IntegrationTest
  setup do
    sign_in users(:admin)
    @certificate_element = certificate_elements(:one)
  end

  test "admin can list certificate elements" do
    get certificate_elements_url
    assert_response :success
  end

  test "admin can create certificate element" do
    assert_difference("CertificateElement.count") do
      post certificate_elements_url, params: {
        certificate_element: {
          active: true, code: "unique_test_code", description: "Descrição",
          example_text: "Exemplo", is_textual: true, name: "Elemento de teste"
        }
      }
    end

    assert_redirected_to certificate_element_url(CertificateElement.order(:created_at).last)
  end

  test "admin can update certificate element" do
    patch certificate_element_url(@certificate_element), params: { certificate_element: { name: "Nome atualizado" } }

    assert_redirected_to certificate_element_url(@certificate_element)
    assert_equal "Nome atualizado", @certificate_element.reload.name
  end

  test "admin can destroy certificate element" do
    assert_difference("CertificateElement.count", -1) do
      delete certificate_element_url(@certificate_element)
    end

    assert_redirected_to certificate_elements_url
  end
end
