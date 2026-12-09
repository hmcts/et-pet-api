class BuildResponseCommand < BaseCommand
  attribute :case_number, :string
  attribute :agree_with_employment_dates, :boolean_with_na
  attribute :defend_claim, :boolean
  attribute :claimants_name, :string
  attribute :agree_with_early_conciliation_details, :boolean
  attribute :date_of_receipt, :datetime
  attribute :disagree_conciliation_reason, :string
  attribute :employment_start, :date
  attribute :employment_end, :date
  attribute :disagree_employment, :string
  attribute :continued_employment, :boolean_with_na
  attribute :agree_with_claimants_description_of_job_or_title, :boolean_with_na
  attribute :disagree_claimants_job_or_title, :string
  attribute :agree_with_claimants_hours, :boolean_with_na
  attribute :queried_hours, :float
  attribute :agree_with_earnings_details, :boolean_with_na
  attribute :queried_pay_before_tax, :float
  attribute :queried_pay_before_tax_period, :string
  attribute :queried_take_home_pay, :float
  attribute :queried_take_home_pay_period, :string
  attribute :agree_with_claimant_notice, :boolean_with_na
  attribute :disagree_claimant_notice_reason, :string
  attribute :agree_with_claimant_pension_benefits, :boolean_with_na
  attribute :disagree_claimant_pension_benefits_reason, :string
  attribute :defend_claim_facts, :string
  attribute :make_employer_contract_claim, :boolean
  attribute :claim_information, :string
  attribute :email_receipt, :string
  attribute :pdf_template_reference, :string, default: 'et3-v4-en'
  attribute :email_template_reference, :string, default: 'et3-v1-en'
  attribute :case_heard_by_preference, :string
  attribute :case_heard_by_preference_reason, :string

  validate :validate_office_code_in_case_number
  validates :pdf_template_reference,
            inclusion: { in: ['et3-v1-en', 'et3-v1-cy', 'et3-v2-en', 'et3-v2-cy', 'et3-v3-en', 'et3-v3-cy', 'et3-v4-en', 'et3-v4-cy'] }
  validates :email_template_reference, inclusion: { in: ['et3-v1-en', 'et3-v1-cy'] }
  validates :queried_hours, numericality: { less_than_or_equal_to: 168.0, greater_than: 0.0 }, allow_nil: true
  validates :case_heard_by_preference, inclusion: { in: ['judge', 'panel', 'no_preference', nil] }
  validates :case_heard_by_preference_reason, presence: true, if: -> { case_heard_by_preference.in?(['judge', 'panel']) }
  validates :case_number, presence: true, format: { with: %r{\A(13|14|16|18|22|23|24|25|26|32|33|41|99|6\d|8\d)\d{5}/\d{4}\z}, message: "invalid format" }
  validates :defend_claim, inclusion: { in: [true, false] }
  validates :defend_claim_facts, length: { maximum: 2500 }, if: :defend_claim
  validates :agree_with_employment_dates, inclusion: { in: ['true', 'false', 'not_applicable', '', nil] }
  validates :continued_employment, inclusion: { in: ['true', 'false', 'not_applicable', '', nil] }
  validates :agree_with_claimants_description_of_job_or_title, inclusion: { in: ['true', 'false', 'not_applicable', '', nil] }
  validates :date_of_receipt, presence: true

  def initialize(*, **)
    super
    self.reference_service = ReferenceService
    self.allocator_service = UploadedFileAllocatorService.new
  end

  def apply(root_object, meta: {})
    apply_root_attributes(attributes, to: root_object)
    allocate_pdf_file(root_object)
    meta.merge! submitted_at: root_object.date_of_receipt, reference: root_object.reference,
                office_address: '',
                office_phone_number: '',
                office_email: '',
                pdf_url: allocator_service.allocated_url
  end

  private

  attr_accessor :reference_service, :allocator_service

  def allocate_pdf_file(root_object)
    allocator_service.allocate('et3_atos_export.pdf', into: root_object)
  end

  def apply_root_attributes(input_data, to:)
    to.attributes = input_data
    if to.case_number.present?
      office_code = to.case_number[0..1]
      to.reference = "#{office_code}#{reference_service.next_number}00"
    end
  end

  def validate_office_code_in_case_number
    return if case_number.nil? || office_present?

    errors.add(:case_number, :invalid_office_code)
  end

  def office_present?
    office_code = case_number[0..1]
    Office.where(code: office_code.to_i).present?
  end
end
