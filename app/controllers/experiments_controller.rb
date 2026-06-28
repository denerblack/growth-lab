class ExperimentsController < ApplicationController
  before_action :set_experiment, only: %i[show edit update destroy start stop simulate]

  # GET /experiments
  def index
    @experiments = Experiment.order(created_at: :desc)
  end

  # GET /experiments/:id  — dashboard de avaliação do experimento
  def show
    @stats = ExperimentStats.new(@experiment)
  end

  # GET /experiments/new
  def new
    @experiment = Experiment.new
  end

  # GET /experiments/:id/edit  (renderiza dentro de um Turbo Frame → edição inline)
  def edit; end

  # POST /experiments
  def create
    @experiment = Experiment.new(experiment_params)
    if @experiment.save
      redirect_to @experiment, notice: "Experimento criado."
    else
      render :new, status: :unprocessable_entity
    end
  end

  # PATCH /experiments/:id  (responde via Turbo Stream → troca só o frame editado)
  def update
    if @experiment.update(experiment_params)
      respond_to do |format|
        format.turbo_stream do
          render turbo_stream: turbo_stream.replace(
            "experiment_#{@experiment.id}",
            partial: "experiments/experiment",
            locals: { experiment: @experiment }
          )
        end
        format.html { redirect_to @experiment, notice: "Atualizado." }
      end
    else
      render :edit, status: :unprocessable_entity
    end
  end

  # DELETE /experiments/:id
  def destroy
    @experiment.destroy
    redirect_to experiments_path, notice: "Experimento removido."
  end

  # PATCH /experiments/:id/start
  def start
    @experiment.update!(status: "running")
    redirect_to @experiment, notice: "Experimento iniciado 🚀"
  end

  # PATCH /experiments/:id/stop  — kill switch
  def stop
    @experiment.update!(status: "stopped")
    redirect_to @experiment, notice: "Experimento parado."
  end

  # POST /experiments/:id/simulate
  # Gera tráfego sintético pra você ver as estatísticas (e o Turbo Stream) em ação.
  # treatment tem conversão um pouco maior, simulando uma variante vencedora.
  def simulate
    ExperimentTrafficSimulator.new(@experiment).call(visitors: 200)
    redirect_to @experiment, notice: "200 visitantes simulados."
  end

  private

  def set_experiment
    @experiment = Experiment.find(params[:id])
  end

  def experiment_params
    params.require(:experiment).permit(:name, :hypothesis, :primary_metric)
  end
end
