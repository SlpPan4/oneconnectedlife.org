class ModuleDefinition
  DEFINITIONS = {
    promise_tracker: {
      name: "Promise Tracker",
      description: "Track promises with integrity. Learn what a promise really is, make them to real people, and build a track record.",
      path: "/promises",
      visibility: :public,
      access_type: :join,
      icon: "clipboard-check",
      color: "blue-500",
      category: :tool
    },
    action_game: {
      name: "The Action Game",
      description: "Gamify focused work with 30-minute action blocks. Commit, focus, review, relax.",
      path: "/actions",
      visibility: :public,
      access_type: :join,
      icon: "play-circle",
      color: "green-500",
      category: :tool
    },
    connection_games: {
      name: "Connection Games",
      description: "Structured games for authentic human connection. In-person and online.",
      path: "/cgames/dashboard",
      visibility: :public,
      access_type: :join,
      icon: "users",
      color: "orange-500",
      category: :project
    },
    friends_on_call: {
      name: "Friends On Call",
      description: "Peer-to-peer support. Declare your availability, reach out when you need someone.",
      path: "/friends",
      visibility: :public,
      access_type: :join,
      icon: "phone",
      color: "pink-500",
      category: :project
    },
    missing_manual: {
      name: "Missing Manual",
      description: "The care and feeding of you. Author a small honest doc and hand it to people you'd like to be known by.",
      path: "/manual",
      visibility: :public,
      access_type: :join,
      icon: "book-open",
      color: "amber-500",
      category: :project
    },
    authentic_dating_club: {
      name: "Authentic Dating Club",
      description: "Values-aligned dating. Apply to join a curated community.",
      path: "/dating",
      visibility: :hidden,
      access_type: :apply,
      icon: "heart",
      color: "rose-500",
      category: :project
    },
    ocl_coaching: {
      name: "One Connected Life Coaching",
      description: "Life coaching grounded in connection, integrity, and alignment.",
      path: "/coaching",
      visibility: :hidden,
      access_type: :apply,
      icon: "compass",
      color: "teal-500",
      category: :project
    },
    authentic_poetry: {
      name: "Authentic Poetry",
      description: "Poetry as duende practice. Read, write, and explore.",
      path: "/poetry",
      visibility: :public,
      access_type: nil,
      icon: "feather",
      color: "violet-500",
      category: :project
    },
    proflow: {
      name: "ProFlow",
      description: "Productivity coaching using Actions, Promises, Planning Game, GTD, and Atomic Habits.",
      path: "/proflow",
      visibility: :hidden,
      access_type: :accept,
      icon: "zap",
      color: "lime-500",
      category: :project
    },
    authentic_embrace: {
      name: "Authentic Embrace",
      description: "Dance and teaching dance with authenticity.",
      path: "/embrace",
      visibility: :hidden,
      access_type: :accept,
      icon: "music",
      color: "fuchsia-500",
      category: :project
    },
    programmer_happiness: {
      name: "Programmer Happiness Project",
      description: "Happiness and fulfillment for developers.",
      path: "/programmer-happiness",
      visibility: :hidden,
      access_type: :accept,
      icon: "code",
      color: "cyan-500",
      category: :project
    },
    cobalt: {
      name: "CoBALT",
      description: "Community Building And Leadership Training. Facilitator training and leadership development.",
      path: "/cobalt",
      visibility: :hidden,
      access_type: :accept,
      icon: "award",
      color: "indigo-500",
      category: :project
    },
    subtle_energy: {
      name: "Subtle Energy",
      description: "Moving chi. Coaching and practice.",
      path: "/subtle-energy",
      visibility: :hidden,
      access_type: :accept,
      icon: "wind",
      color: "emerald-500",
      category: :project
    },
    grey_list: {
      name: "The Grey List",
      description: "Mediation for accused community leaders. An alternative to cancellation.",
      path: "/grey-list",
      visibility: :hidden,
      access_type: :accept,
      icon: "shield",
      color: "slate-500",
      category: :project
    },
    before_you_leave: {
      name: "Before You Leave",
      description: "Support with radical honesty.",
      path: "/before-you-leave",
      visibility: :hidden,
      access_type: nil,
      icon: "sun",
      color: "yellow-500",
      category: :project
    },
    education: {
      name: "Education",
      description: "Reimagining school. A network of self-directed learning communities close to nature.",
      path: "/education",
      visibility: :public,
      access_type: :join,
      icon: "book",
      color: "purple-600",
      category: :project
    },
    integral: {
      name: "Integral Development",
      description: "Adult development, integral theory, ensoulment, and the developmental backbone of OCL.",
      path: "/integral",
      visibility: :hidden,
      access_type: :accept,
      icon: "layers",
      color: "sky-500",
      category: :project
    },
    anam_cara: {
      name: "Anam Cara",
      description: "Soul friend check-ins. Connect to source. Spiritual direction and contemplative practice.",
      path: "/anam-cara",
      visibility: :hidden,
      access_type: :accept,
      icon: "flame",
      color: "red-500",
      category: :project
    },
    welcome: {
      name: "Welcome What Is",
      description: "Gentle check-ins throughout the day. Welcome whatever feeling is here — not fix it, not observe it. A safety net for staying connected to yourself.",
      path: "/welcome",
      visibility: :public,
      access_type: :join,
      icon: "hand-raised",
      color: "stone-500",
      category: :tool
    }
  }.freeze

  attr_reader :key, :path, :icon

  def initialize(key)
    attrs = DEFINITIONS.fetch(key)
    @key = key
    @path = attrs[:path]
    @icon = attrs[:icon]
    @defaults = attrs
    @override = ModuleSetting.find_by(module_key: key)
  end

  def name
    @override&.name.presence || @defaults[:name]
  end

  def description
    @override&.description.presence || @defaults[:description]
  end

  def visibility
    (@override&.visibility.presence || @defaults[:visibility]).to_sym
  end

  def access_type
    val = @override&.access_type.presence || @defaults[:access_type]
    val&.to_sym
  end

  def color
    @override&.color.presence || @defaults[:color]
  end

  def public?
    visibility == :public
  end

  def hidden?
    visibility == :hidden
  end

  def joinable?
    access_type == :join
  end

  def requires_application?
    access_type == :apply
  end

  def invite_only?
    access_type == :accept
  end

  def requires_payment?
    access_type == :unlock
  end

  def available?
    access_type.present?
  end

  def category
    @defaults[:category] || :project
  end

  def project?
    category == :project
  end

  def tool?
    category == :tool
  end

  def always_display?
    @defaults[:always_display] == true
  end

  def has_route?
    Rails.application.routes.recognize_path(path, method: :get)
    true
  rescue ActionController::RoutingError
    false
  end

  class << self
    def all
      DEFINITIONS.keys.map { |key| new(key) }
    end

    def public_modules
      all.select(&:public?)
    end

    def find(key)
      key = key.to_sym
      raise ArgumentError, "Unknown module: #{key}" unless DEFINITIONS.key?(key)
      new(key)
    end

    def for_path(request_path)
      all.find { |m| request_path.start_with?(m.path) }
    end

    def keys
      DEFINITIONS.keys
    end
  end
end
