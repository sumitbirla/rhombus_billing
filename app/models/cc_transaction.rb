# == Schema Information
#
# Table name: bill_cc_transactions
#
#  id                :integer          not null, primary key
#  action            :string(255)      not null
#  amount            :decimal(8, 2)    not null
#  data              :text(65535)
#  gateway           :string(255)      not null
#  result            :string(255)      not null
#  created_at        :datetime         not null
#  updated_at        :datetime         not null
#  payment_method_id :integer
#
# Indexes
#
#  index_bill_cc_transactions_on_payment_method_id  (payment_method_id)
#

class CcTransaction < ActiveRecord::Base
  include Exportable

  self.table_name = "bill_cc_transactions"
  belongs_to :payment_method
  validates_presence_of :gateway, :action, :amount, :result

  # The gateway's reply, stored as a YAML dump of an
  # ActiveMerchant::Billing::Response. Read back as plain data (no Ruby
  # objects are built); nil if it can't be read.
  def gateway_response
    return @gateway_response if defined?(@gateway_response)

    @gateway_response = begin
      yaml = data.to_s.sub(%r{\A--- !ruby/object:\S+}, "---")
      parsed = YAML.safe_load(yaml, permitted_classes: [Symbol, Date, Time, BigDecimal], aliases: true)
      parsed.is_a?(Hash) ? parsed : nil
    rescue StandardError
      nil
    end
  end

  # PUNDIT
  def self.policy_class
    ApplicationPolicy
  end
end
