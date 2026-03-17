class EmailTemplatesController < ApplicationController
  def index
    @email_templates = EmailTemplate.all
  end

  def edit
    @email_template = EmailTemplate.find(params[:id])
  end

  def update
    @email_template = EmailTemplate.find(params[:id])
    if @email_template.update(template_params)
      redirect_to email_templates_path, notice: 'Template updated successfully.'
    else
      render :edit
    end
  end

  private

  def template_params
    params.require(:email_template).permit(:name, :subject, :body)
  end
end
