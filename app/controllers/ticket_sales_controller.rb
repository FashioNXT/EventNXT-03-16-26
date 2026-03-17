class TicketSalesController < ApplicationController
  def destroy
    @sale = TicketSale.find(params[:id])
    @event = @sale.event
    @sale.destroy
    redirect_to event_path(@event), notice: 'Record deleted.'
  end
end
