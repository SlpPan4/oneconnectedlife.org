class PoemsController < ApplicationController
  allow_unauthenticated_access

  def index
    @poems = Poem.all
    @poems = @poems.tagged(params[:tag]) if params[:tag].present?
    @poems = @poems.where(poem_type: params[:type]) if params[:type].in?(Poem::TYPES)
    @poems = @poems.where(poet_name: params[:poet]) if params[:poet].present?
    @poems = @poems.where(collection_name: params[:collection]) if params[:collection].present?

    if params[:search].present?
      term = "%#{params[:search]}%"
      @poems = @poems.where("title LIKE ? OR poet_name LIKE ? OR full_text LIKE ?", term, term, term)
    end

    @poems = apply_sort(@poems)

    @tags = Poem.pluck(:tags).flatten.uniq.compact.sort
    @poets = Poem.curated.distinct.pluck(:poet_name).compact.sort
    @collections = Poem.originals.distinct.pluck(:collection_name).compact.sort
  end

  def show
    @poem = Poem.find_by!(slug: params[:id])
  end

  private

  def apply_sort(scope)
    case params[:sort]
    when "title_asc" then scope.order(title: :asc)
    when "title_desc" then scope.order(title: :desc)
    when "date_asc" then scope.order(Arel.sql("COALESCE(date_written, '9999-12-31') ASC, title ASC"))
    when "date_desc" then scope.order(Arel.sql("COALESCE(date_written, '0001-01-01') DESC, title ASC"))
    when "number_asc" then scope.order(Arel.sql("COALESCE(number, 9999) ASC, title ASC"))
    when "number_desc" then scope.order(Arel.sql("COALESCE(number, 0) DESC, title ASC"))
    when "first_line_asc" then scope.order(Arel.sql("SUBSTR(full_text, 1, INSTR(full_text || X'0A', X'0A') - 1) ASC"))
    when "first_line_desc" then scope.order(Arel.sql("SUBSTR(full_text, 1, INSTR(full_text || X'0A', X'0A') - 1) DESC"))
    else scope.ordered
    end
  end
end
