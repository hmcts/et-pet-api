require_relative 'base'
module EtApi
  module Test
    module FileObjects
      module Et3PdfFileSection
        class HeaderSection < ::EtApi::Test::FileObjects::Et3PdfFileSection::Base
          def has_contents_for?(response:)
            # @TODO Review this conditional after march 2019 - once the pdf has been sorted, it should have the date_received and rtf fields
            if template == 'et3-v2-cy'
              expected_values = {
                case_number: response[:case_number],
                date_received: formatted_date(response[:date_of_receipt].in_time_zone('London'))
              }
              expect(mapped_field_values).to eql(expected_values)
            else
              expected_values = {
                case_number: response[:case_number],
                date_received: formatted_date(response[:date_of_receipt].in_time_zone('London')),
                rtf: response[:additional_information_key].present?
              }
              expect(mapped_field_values).to eql(expected_values)
            end
          end
        end
      end
    end
  end
end
