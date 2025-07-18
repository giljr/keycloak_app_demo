class PagesController < ApplicationController
  require "jwt"
  require "net/http"
  require "json"

  REALM = ENV.fetch("KEYCLOAK_REALM")
  SITE  = ENV.fetch("KEYCLOAK_SITE")

  def secured
    info = current_user_info
    if info[:roles].include?("user")
      @user_info = info
      render "secured"
    else
      render plain: "Unauthorized", status: :unauthorized
    end
  end


  def admin
    info = current_user_info
    if info[:roles].include?("admin")
      @user_info = info
      render "admin"
    else
      render plain: "Unauthorized", status: :unauthorized
    end
  end

  def logout
    reset_session

    cookies.delete(
      Rails.application.config.session_options[:key],
      domain: :all,
      path: '/',
      secure: Rails.env.production?,
      httponly: true
    )

    keycloak_logout_url = "#{SITE}/realms/#{REALM}/protocol/openid-connect/logout"
    redirect_uri = CGI.escape(root_url)
    redirect_to "#{keycloak_logout_url}?redirect_uri=#{redirect_uri}"
  end

  def current_user_info
    {
      user_id: session[:user_id],
      roles: session[:roles] || []
    }
  end

 end
