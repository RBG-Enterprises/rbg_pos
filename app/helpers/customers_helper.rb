module CustomersHelper
  def customer_avatar(customer, size: 50)
    if customer_avatar_available?(customer)
      image_tag(customer.avatar, height: size, width: size, class: "rounded-circle customers-avatar", alt: customer.full_name)
    else
      initials = customer_initials(customer)
      content_tag(:div, class: "customers-avatar customers-avatar-initials", style: "width:#{size}px;height:#{size}px;font-size:#{size * 0.4}px;", aria: { label: customer.full_name }, role: "img") do
        content_tag(:span, initials)
      end
    end
  end

  def customer_initials(customer)
    first = customer.first_name.to_s.strip.first
    last = customer.last_name.to_s.strip.first
    (first || "").upcase + (last || "").upcase
  end

  def customer_avatar_available?(customer)
    return false if customer.blank? || !customer.avatar.attached?
    blob = customer.avatar.blob
    return false if blob.nil?
    blob.service.exist?(blob.key)
  rescue StandardError
    # If the storage check itself fails (e.g. permissions), attempt render.
    true
  end

  # The cash that actually moved for an account entry: debits to a
  # cashier's cash on hand account (credits for a void entry, which
  # reverses them). A cash sale entry also carries receivable, discount
  # and cost of goods debits, so a plain debit sum overstates it.
  def customer_entry_cash_amount(entry)
    @customer_cash_account_ids ||= User.cash_on_hand_accounts.pluck(:id)
    amounts = entry.void_entry? ? entry.credit_amounts : entry.debit_amounts
    cash = amounts.select { |amount| @customer_cash_account_ids.include?(amount.account_id) }.sum(&:amount)
    cash.zero? ? amounts.sum(&:amount) : cash
  end
end
