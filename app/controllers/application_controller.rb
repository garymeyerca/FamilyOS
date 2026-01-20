class ApplicationController < ActionController::Base
  allow_browser versions: :modern
  stale_when_importmap_changes

  before_action :set_current_attributes

  helper_method :current_person, :current_household, :signed_in?, :current_session

  private

  def authenticate!
    unless signed_in?
      redirect_to login_path, alert: "Please sign in to continue."
    end
  end

  def authenticate_parent!
    authenticate!
    return if performed?
    unless current_person&.can_manage_household?
      redirect_to dashboard_path, alert: "You don't have permission to do that."
    end
  end

  def current_session
    return @current_session if defined?(@current_session)
    @current_session = Session.active.find_by(token: session[:session_token])
  end

  def current_person
    return @current_person if defined?(@current_person)
    @current_person = current_session&.person
  end

  def current_household
    return @current_household if defined?(@current_household)
    @current_household = current_person&.household
  end

  def signed_in?
    current_person.present?
  end

  def sign_in(person)
    auth_session = person.sessions.create!(
      ip_address: request.remote_ip,
      user_agent: request.user_agent
    )
    session[:session_token] = auth_session.token

    Current.session = auth_session
    Current.person = person
    Current.household = person.household
  end

  def sign_out
    current_session&.destroy
    session.delete(:session_token)
    @current_session = nil
    @current_person = nil
    @current_household = nil
  end

  def set_current_attributes
    Current.session = current_session
    Current.person = current_person
    Current.household = current_household
  end
end
