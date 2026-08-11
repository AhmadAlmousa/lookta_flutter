export type Json =
  | string
  | number
  | boolean
  | null
  | { [key: string]: Json | undefined }
  | Json[];

export type Database = {
  // Allows to automatically instantiate createClient with right options
  // instead of createClient<Database, { PostgrestVersion: 'XX' }>(URL, KEY)
  __InternalSupabase: {
    PostgrestVersion: "14.5";
  };
  public: {
    Tables: {
      affiliate_clicks: {
        Row: {
          anonymous_session_id: string | null;
          campaign_id: string | null;
          clicked_at: string;
          country_code: string;
          currency_code: string;
          id: string;
          idempotency_key: string;
          placement: string;
          product_id: string | null;
          safe_tracking_id: string;
          source_ali_product_id: string | null;
          source_product_slug: string | null;
          user_id: string | null;
        };
        Insert: {
          anonymous_session_id?: string | null;
          campaign_id?: string | null;
          clicked_at?: string;
          country_code: string;
          currency_code: string;
          id?: string;
          idempotency_key: string;
          placement: string;
          product_id?: string | null;
          safe_tracking_id: string;
          source_ali_product_id?: string | null;
          source_product_slug?: string | null;
          user_id?: string | null;
        };
        Update: {
          anonymous_session_id?: string | null;
          campaign_id?: string | null;
          clicked_at?: string;
          country_code?: string;
          currency_code?: string;
          id?: string;
          idempotency_key?: string;
          placement?: string;
          product_id?: string | null;
          safe_tracking_id?: string;
          source_ali_product_id?: string | null;
          source_product_slug?: string | null;
          user_id?: string | null;
        };
        Relationships: [
          {
            foreignKeyName: "affiliate_clicks_campaign_id_fkey";
            columns: ["campaign_id"];
            isOneToOne: false;
            referencedRelation: "product_campaigns";
            referencedColumns: ["id"];
          },
          {
            foreignKeyName: "affiliate_clicks_product_id_fkey";
            columns: ["product_id"];
            isOneToOne: false;
            referencedRelation: "products";
            referencedColumns: ["id"];
          },
          {
            foreignKeyName: "affiliate_clicks_user_id_fkey";
            columns: ["user_id"];
            isOneToOne: false;
            referencedRelation: "profiles";
            referencedColumns: ["id"];
          },
        ];
      };
      affiliate_data_alerts: {
        Row: {
          acknowledged_at: string | null;
          acknowledged_by: string | null;
          after_value: Json | null;
          alert_type: string;
          before_value: Json | null;
          id: string;
          observed_at: string;
          product_id: string;
        };
        Insert: {
          acknowledged_at?: string | null;
          acknowledged_by?: string | null;
          after_value?: Json | null;
          alert_type: string;
          before_value?: Json | null;
          id?: string;
          observed_at?: string;
          product_id: string;
        };
        Update: {
          acknowledged_at?: string | null;
          acknowledged_by?: string | null;
          after_value?: Json | null;
          alert_type?: string;
          before_value?: Json | null;
          id?: string;
          observed_at?: string;
          product_id?: string;
        };
        Relationships: [
          {
            foreignKeyName: "affiliate_data_alerts_acknowledged_by_fkey";
            columns: ["acknowledged_by"];
            isOneToOne: false;
            referencedRelation: "profiles";
            referencedColumns: ["id"];
          },
          {
            foreignKeyName: "affiliate_data_alerts_product_id_fkey";
            columns: ["product_id"];
            isOneToOne: false;
            referencedRelation: "products";
            referencedColumns: ["id"];
          },
        ];
      };
      affiliate_link_cache: {
        Row: {
          campaign_id: string | null;
          country_code: string;
          created_at: string;
          currency_code: string;
          destination_url: string;
          expires_at: string;
          id: string;
          product_id: string;
        };
        Insert: {
          campaign_id?: string | null;
          country_code: string;
          created_at?: string;
          currency_code: string;
          destination_url: string;
          expires_at: string;
          id?: string;
          product_id: string;
        };
        Update: {
          campaign_id?: string | null;
          country_code?: string;
          created_at?: string;
          currency_code?: string;
          destination_url?: string;
          expires_at?: string;
          id?: string;
          product_id?: string;
        };
        Relationships: [
          {
            foreignKeyName: "affiliate_link_cache_campaign_id_fkey";
            columns: ["campaign_id"];
            isOneToOne: false;
            referencedRelation: "product_campaigns";
            referencedColumns: ["id"];
          },
          {
            foreignKeyName: "affiliate_link_cache_product_id_fkey";
            columns: ["product_id"];
            isOneToOne: false;
            referencedRelation: "products";
            referencedColumns: ["id"];
          },
        ];
      };
      affiliate_order_status_history: {
        Row: {
          id: number;
          normalized_status: string;
          observed_at: string;
          order_id: string;
          source_payload: Json;
          source_status: string | null;
        };
        Insert: {
          id?: never;
          normalized_status: string;
          observed_at?: string;
          order_id: string;
          source_payload?: Json;
          source_status?: string | null;
        };
        Update: {
          id?: never;
          normalized_status?: string;
          observed_at?: string;
          order_id?: string;
          source_payload?: Json;
          source_status?: string | null;
        };
        Relationships: [
          {
            foreignKeyName: "affiliate_order_status_history_order_id_fkey";
            columns: ["order_id"];
            isOneToOne: false;
            referencedRelation: "affiliate_orders";
            referencedColumns: ["id"];
          },
        ];
      };
      affiliate_order_sync_state: {
        Row: {
          cursor_value: string | null;
          last_started_at: string | null;
          last_succeeded_at: string | null;
          stream_key: string;
          updated_at: string;
        };
        Insert: {
          cursor_value?: string | null;
          last_started_at?: string | null;
          last_succeeded_at?: string | null;
          stream_key: string;
          updated_at?: string;
        };
        Update: {
          cursor_value?: string | null;
          last_started_at?: string | null;
          last_succeeded_at?: string | null;
          stream_key?: string;
          updated_at?: string;
        };
        Relationships: [];
      };
      affiliate_orders: {
        Row: {
          ali_product_id: string | null;
          attributed_click_id: string | null;
          country_code: string | null;
          created_at: string;
          currency_code: string | null;
          estimated_commission: number | null;
          external_order_id: string;
          gross_amount: number | null;
          id: string;
          normalized_status: string;
          ordered_at: string | null;
          product_id: string | null;
          settled_at: string | null;
          settled_commission: number | null;
          source_payload: Json;
          units: number;
          updated_at: string;
        };
        Insert: {
          ali_product_id?: string | null;
          attributed_click_id?: string | null;
          country_code?: string | null;
          created_at?: string;
          currency_code?: string | null;
          estimated_commission?: number | null;
          external_order_id: string;
          gross_amount?: number | null;
          id?: string;
          normalized_status: string;
          ordered_at?: string | null;
          product_id?: string | null;
          settled_at?: string | null;
          settled_commission?: number | null;
          source_payload?: Json;
          units?: number;
          updated_at?: string;
        };
        Update: {
          ali_product_id?: string | null;
          attributed_click_id?: string | null;
          country_code?: string | null;
          created_at?: string;
          currency_code?: string | null;
          estimated_commission?: number | null;
          external_order_id?: string;
          gross_amount?: number | null;
          id?: string;
          normalized_status?: string;
          ordered_at?: string | null;
          product_id?: string | null;
          settled_at?: string | null;
          settled_commission?: number | null;
          source_payload?: Json;
          units?: number;
          updated_at?: string;
        };
        Relationships: [
          {
            foreignKeyName: "affiliate_orders_attributed_click_id_fkey";
            columns: ["attributed_click_id"];
            isOneToOne: false;
            referencedRelation: "affiliate_clicks";
            referencedColumns: ["id"];
          },
          {
            foreignKeyName: "affiliate_orders_product_id_fkey";
            columns: ["product_id"];
            isOneToOne: false;
            referencedRelation: "products";
            referencedColumns: ["id"];
          },
        ];
      };
      affiliate_promotions: {
        Row: {
          benefit: string;
          code: string | null;
          country_code: string;
          eligibility: Json;
          ends_at: string | null;
          id: string;
          is_active: boolean;
          product_id: string | null;
          source_payload: Json;
          starts_at: string | null;
        };
        Insert: {
          benefit: string;
          code?: string | null;
          country_code: string;
          eligibility?: Json;
          ends_at?: string | null;
          id?: string;
          is_active?: boolean;
          product_id?: string | null;
          source_payload?: Json;
          starts_at?: string | null;
        };
        Update: {
          benefit?: string;
          code?: string | null;
          country_code?: string;
          eligibility?: Json;
          ends_at?: string | null;
          id?: string;
          is_active?: boolean;
          product_id?: string | null;
          source_payload?: Json;
          starts_at?: string | null;
        };
        Relationships: [
          {
            foreignKeyName: "affiliate_promotions_product_id_fkey";
            columns: ["product_id"];
            isOneToOne: false;
            referencedRelation: "products";
            referencedColumns: ["id"];
          },
        ];
      };
      ali_market_snapshots: {
        Row: {
          commission_percent: number | null;
          country_code: string;
          currency_code: string;
          delivery_max_days: number | null;
          delivery_min_days: number | null;
          id: number;
          is_available: boolean | null;
          observed_at: string;
          price_amount: number | null;
          product_id: string;
          promotion: Json | null;
          shipping_amount: number | null;
          tax_amount: number | null;
        };
        Insert: {
          commission_percent?: number | null;
          country_code: string;
          currency_code: string;
          delivery_max_days?: number | null;
          delivery_min_days?: number | null;
          id?: never;
          is_available?: boolean | null;
          observed_at?: string;
          price_amount?: number | null;
          product_id: string;
          promotion?: Json | null;
          shipping_amount?: number | null;
          tax_amount?: number | null;
        };
        Update: {
          commission_percent?: number | null;
          country_code?: string;
          currency_code?: string;
          delivery_max_days?: number | null;
          delivery_min_days?: number | null;
          id?: never;
          is_available?: boolean | null;
          observed_at?: string;
          price_amount?: number | null;
          product_id?: string;
          promotion?: Json | null;
          shipping_amount?: number | null;
          tax_amount?: number | null;
        };
        Relationships: [
          {
            foreignKeyName: "ali_market_snapshots_product_id_fkey";
            columns: ["product_id"];
            isOneToOne: false;
            referencedRelation: "products";
            referencedColumns: ["id"];
          },
        ];
      };
      ali_product_availability_state: {
        Row: {
          confirmed_available: boolean | null;
          consecutive_available_count: number;
          consecutive_unavailable_count: number;
          country_code: string;
          last_observed_at: string | null;
          product_id: string;
          updated_at: string;
        };
        Insert: {
          confirmed_available?: boolean | null;
          consecutive_available_count?: number;
          consecutive_unavailable_count?: number;
          country_code: string;
          last_observed_at?: string | null;
          product_id: string;
          updated_at?: string;
        };
        Update: {
          confirmed_available?: boolean | null;
          consecutive_available_count?: number;
          consecutive_unavailable_count?: number;
          country_code?: string;
          last_observed_at?: string | null;
          product_id?: string;
          updated_at?: string;
        };
        Relationships: [
          {
            foreignKeyName: "ali_product_availability_state_product_id_fkey";
            columns: ["product_id"];
            isOneToOne: false;
            referencedRelation: "products";
            referencedColumns: ["id"];
          },
        ];
      };
      ali_product_observations: {
        Row: {
          availability: string | null;
          id: number;
          observed_at: string;
          orders_30d: number | null;
          positive_feedback_percent: number | null;
          price_amount: number | null;
          price_currency: string | null;
          product_id: string;
          source_payload: Json;
        };
        Insert: {
          availability?: string | null;
          id?: never;
          observed_at?: string;
          orders_30d?: number | null;
          positive_feedback_percent?: number | null;
          price_amount?: number | null;
          price_currency?: string | null;
          product_id: string;
          source_payload?: Json;
        };
        Update: {
          availability?: string | null;
          id?: never;
          observed_at?: string;
          orders_30d?: number | null;
          positive_feedback_percent?: number | null;
          price_amount?: number | null;
          price_currency?: string | null;
          product_id?: string;
          source_payload?: Json;
        };
        Relationships: [
          {
            foreignKeyName: "ali_product_observations_product_id_fkey";
            columns: ["product_id"];
            isOneToOne: false;
            referencedRelation: "products";
            referencedColumns: ["id"];
          },
        ];
      };
      ali_product_snapshots: {
        Row: {
          accepted_at: string;
          accepted_by: string | null;
          orders_30d: number | null;
          positive_feedback_percent: number | null;
          price_amount: number | null;
          price_currency: string | null;
          product_id: string;
          source_payload: Json;
        };
        Insert: {
          accepted_at?: string;
          accepted_by?: string | null;
          orders_30d?: number | null;
          positive_feedback_percent?: number | null;
          price_amount?: number | null;
          price_currency?: string | null;
          product_id: string;
          source_payload: Json;
        };
        Update: {
          accepted_at?: string;
          accepted_by?: string | null;
          orders_30d?: number | null;
          positive_feedback_percent?: number | null;
          price_amount?: number | null;
          price_currency?: string | null;
          product_id?: string;
          source_payload?: Json;
        };
        Relationships: [
          {
            foreignKeyName: "ali_product_snapshots_accepted_by_fkey";
            columns: ["accepted_by"];
            isOneToOne: false;
            referencedRelation: "profiles";
            referencedColumns: ["id"];
          },
          {
            foreignKeyName: "ali_product_snapshots_product_id_fkey";
            columns: ["product_id"];
            isOneToOne: true;
            referencedRelation: "products";
            referencedColumns: ["id"];
          },
        ];
      };
      ali_source_categories: {
        Row: {
          category_id: string | null;
          first_seen_at: string;
          id: number;
          last_seen_at: string;
          source_category_id: string;
          source_name: string;
        };
        Insert: {
          category_id?: string | null;
          first_seen_at?: string;
          id?: never;
          last_seen_at?: string;
          source_category_id: string;
          source_name: string;
        };
        Update: {
          category_id?: string | null;
          first_seen_at?: string;
          id?: never;
          last_seen_at?: string;
          source_category_id?: string;
          source_name?: string;
        };
        Relationships: [
          {
            foreignKeyName: "ali_source_categories_category_id_fkey";
            columns: ["category_id"];
            isOneToOne: false;
            referencedRelation: "categories";
            referencedColumns: ["id"];
          },
        ];
      };
      analytics_report_subscriptions: {
        Row: {
          created_at: string;
          delivery: Database["public"]["Enums"]["delivery_mode"];
          frequency: string;
          hour: number;
          id: string;
          is_active: boolean;
          last_sent_at: string | null;
          next_send_at: string;
          timezone: string;
          updated_at: string;
          user_id: string;
          weekday: number | null;
        };
        Insert: {
          created_at?: string;
          delivery?: Database["public"]["Enums"]["delivery_mode"];
          frequency: string;
          hour: number;
          id?: string;
          is_active?: boolean;
          last_sent_at?: string | null;
          next_send_at: string;
          timezone: string;
          updated_at?: string;
          user_id: string;
          weekday?: number | null;
        };
        Update: {
          created_at?: string;
          delivery?: Database["public"]["Enums"]["delivery_mode"];
          frequency?: string;
          hour?: number;
          id?: string;
          is_active?: boolean;
          last_sent_at?: string | null;
          next_send_at?: string;
          timezone?: string;
          updated_at?: string;
          user_id?: string;
          weekday?: number | null;
        };
        Relationships: [
          {
            foreignKeyName: "analytics_report_subscriptions_user_id_fkey";
            columns: ["user_id"];
            isOneToOne: true;
            referencedRelation: "profiles";
            referencedColumns: ["id"];
          },
        ];
      };
      app_config: {
        Row: {
          config_key: string;
          is_public: boolean;
          updated_at: string;
          updated_by: string | null;
          value: Json;
        };
        Insert: {
          config_key: string;
          is_public?: boolean;
          updated_at?: string;
          updated_by?: string | null;
          value: Json;
        };
        Update: {
          config_key?: string;
          is_public?: boolean;
          updated_at?: string;
          updated_by?: string | null;
          value?: Json;
        };
        Relationships: [
          {
            foreignKeyName: "app_config_updated_by_fkey";
            columns: ["updated_by"];
            isOneToOne: false;
            referencedRelation: "profiles";
            referencedColumns: ["id"];
          },
        ];
      };
      app_settings: {
        Row: {
          default_language: string;
          default_theme: string;
          saved_search_default_digest_hours: number;
          singleton: boolean;
          supported_languages: string[];
          updated_at: string;
          updated_by: string | null;
        };
        Insert: {
          default_language?: string;
          default_theme?: string;
          saved_search_default_digest_hours?: number;
          singleton?: boolean;
          supported_languages?: string[];
          updated_at?: string;
          updated_by?: string | null;
        };
        Update: {
          default_language?: string;
          default_theme?: string;
          saved_search_default_digest_hours?: number;
          singleton?: boolean;
          supported_languages?: string[];
          updated_at?: string;
          updated_by?: string | null;
        };
        Relationships: [
          {
            foreignKeyName: "app_settings_updated_by_fkey";
            columns: ["updated_by"];
            isOneToOne: false;
            referencedRelation: "profiles";
            referencedColumns: ["id"];
          },
        ];
      };
      audit_events: {
        Row: {
          action: string;
          actor_id: string | null;
          after_value: Json | null;
          before_value: Json | null;
          created_at: string;
          entity_id: string | null;
          entity_type: string;
          id: number;
        };
        Insert: {
          action: string;
          actor_id?: string | null;
          after_value?: Json | null;
          before_value?: Json | null;
          created_at?: string;
          entity_id?: string | null;
          entity_type: string;
          id?: never;
        };
        Update: {
          action?: string;
          actor_id?: string | null;
          after_value?: Json | null;
          before_value?: Json | null;
          created_at?: string;
          entity_id?: string | null;
          entity_type?: string;
          id?: never;
        };
        Relationships: [
          {
            foreignKeyName: "audit_events_actor_id_fkey";
            columns: ["actor_id"];
            isOneToOne: false;
            referencedRelation: "profiles";
            referencedColumns: ["id"];
          },
        ];
      };
      categories: {
        Row: {
          created_at: string;
          default_name: string;
          emoji: string | null;
          id: string;
          is_visible: boolean;
          parent_id: string | null;
          slug: string;
          sort_order: number;
          updated_at: string;
        };
        Insert: {
          created_at?: string;
          default_name: string;
          emoji?: string | null;
          id?: string;
          is_visible?: boolean;
          parent_id?: string | null;
          slug: string;
          sort_order?: number;
          updated_at?: string;
        };
        Update: {
          created_at?: string;
          default_name?: string;
          emoji?: string | null;
          id?: string;
          is_visible?: boolean;
          parent_id?: string | null;
          slug?: string;
          sort_order?: number;
          updated_at?: string;
        };
        Relationships: [
          {
            foreignKeyName: "categories_parent_id_fkey";
            columns: ["parent_id"];
            isOneToOne: false;
            referencedRelation: "categories";
            referencedColumns: ["id"];
          },
        ];
      };
      category_translations: {
        Row: {
          category_id: string;
          description: string | null;
          language_code: string;
          name: string;
        };
        Insert: {
          category_id: string;
          description?: string | null;
          language_code: string;
          name: string;
        };
        Update: {
          category_id?: string;
          description?: string | null;
          language_code?: string;
          name?: string;
        };
        Relationships: [
          {
            foreignKeyName: "category_translations_category_id_fkey";
            columns: ["category_id"];
            isOneToOne: false;
            referencedRelation: "categories";
            referencedColumns: ["id"];
          },
        ];
      };
      collection_products: {
        Row: {
          added_at: string;
          collection_id: string;
          product_id: string;
          sort_order: number;
        };
        Insert: {
          added_at?: string;
          collection_id: string;
          product_id: string;
          sort_order?: number;
        };
        Update: {
          added_at?: string;
          collection_id?: string;
          product_id?: string;
          sort_order?: number;
        };
        Relationships: [
          {
            foreignKeyName: "collection_products_collection_id_fkey";
            columns: ["collection_id"];
            isOneToOne: false;
            referencedRelation: "collections";
            referencedColumns: ["id"];
          },
          {
            foreignKeyName: "collection_products_product_id_fkey";
            columns: ["product_id"];
            isOneToOne: false;
            referencedRelation: "products";
            referencedColumns: ["id"];
          },
        ];
      };
      collections: {
        Row: {
          created_at: string;
          created_by: string;
          default_description: string;
          default_title: string;
          ends_at: string | null;
          id: string;
          is_active: boolean;
          slug: string;
          starts_at: string | null;
          translations: Json;
          updated_at: string;
        };
        Insert: {
          created_at?: string;
          created_by: string;
          default_description?: string;
          default_title: string;
          ends_at?: string | null;
          id?: string;
          is_active?: boolean;
          slug: string;
          starts_at?: string | null;
          translations?: Json;
          updated_at?: string;
        };
        Update: {
          created_at?: string;
          created_by?: string;
          default_description?: string;
          default_title?: string;
          ends_at?: string | null;
          id?: string;
          is_active?: boolean;
          slug?: string;
          starts_at?: string | null;
          translations?: Json;
          updated_at?: string;
        };
        Relationships: [
          {
            foreignKeyName: "collections_created_by_fkey";
            columns: ["created_by"];
            isOneToOne: false;
            referencedRelation: "profiles";
            referencedColumns: ["id"];
          },
        ];
      };
      comparison_workspace_items: {
        Row: {
          product_id: string;
          sort_order: number;
          workspace_id: string;
        };
        Insert: {
          product_id: string;
          sort_order: number;
          workspace_id: string;
        };
        Update: {
          product_id?: string;
          sort_order?: number;
          workspace_id?: string;
        };
        Relationships: [
          {
            foreignKeyName: "comparison_workspace_items_product_id_fkey";
            columns: ["product_id"];
            isOneToOne: false;
            referencedRelation: "products";
            referencedColumns: ["id"];
          },
          {
            foreignKeyName: "comparison_workspace_items_workspace_id_fkey";
            columns: ["workspace_id"];
            isOneToOne: false;
            referencedRelation: "comparison_workspaces";
            referencedColumns: ["id"];
          },
        ];
      };
      comparison_workspaces: {
        Row: {
          country_code: string;
          created_at: string;
          currency_code: string;
          id: string;
          name: string;
          owner_id: string;
          updated_at: string;
        };
        Insert: {
          country_code?: string;
          created_at?: string;
          currency_code?: string;
          id?: string;
          name: string;
          owner_id: string;
          updated_at?: string;
        };
        Update: {
          country_code?: string;
          created_at?: string;
          currency_code?: string;
          id?: string;
          name?: string;
          owner_id?: string;
          updated_at?: string;
        };
        Relationships: [
          {
            foreignKeyName: "comparison_workspaces_owner_id_fkey";
            columns: ["owner_id"];
            isOneToOne: false;
            referencedRelation: "profiles";
            referencedColumns: ["id"];
          },
        ];
      };
      curator_follows: {
        Row: {
          created_at: string;
          curator_id: string;
          user_id: string;
        };
        Insert: {
          created_at?: string;
          curator_id: string;
          user_id: string;
        };
        Update: {
          created_at?: string;
          curator_id?: string;
          user_id?: string;
        };
        Relationships: [
          {
            foreignKeyName: "curator_follows_curator_id_fkey";
            columns: ["curator_id"];
            isOneToOne: false;
            referencedRelation: "profiles";
            referencedColumns: ["id"];
          },
          {
            foreignKeyName: "curator_follows_user_id_fkey";
            columns: ["user_id"];
            isOneToOne: false;
            referencedRelation: "profiles";
            referencedColumns: ["id"];
          },
        ];
      };
      fx_rates: {
        Row: {
          base_currency: string;
          expires_at: string;
          observed_at: string;
          quote_currency: string;
          rate: number;
          source_name: string;
        };
        Insert: {
          base_currency: string;
          expires_at: string;
          observed_at: string;
          quote_currency: string;
          rate: number;
          source_name: string;
        };
        Update: {
          base_currency?: string;
          expires_at?: string;
          observed_at?: string;
          quote_currency?: string;
          rate?: number;
          source_name?: string;
        };
        Relationships: [];
      };
      homepage_blocks: {
        Row: {
          campaign_id: string | null;
          category_id: string | null;
          collection_id: string | null;
          column_span: number;
          curator_id: string | null;
          default_title: string;
          ends_at: string | null;
          id: string;
          is_visible: boolean;
          layout_id: string;
          presentation: string;
          product_id: string | null;
          product_limit: number;
          query_key: string | null;
          row_span: number;
          sort_order: number;
          source_kind: string;
          starts_at: string | null;
          static_media: Json | null;
          style: Json;
          tag_id: string | null;
          translations: Json;
          updated_at: string;
        };
        Insert: {
          campaign_id?: string | null;
          category_id?: string | null;
          collection_id?: string | null;
          column_span?: number;
          curator_id?: string | null;
          default_title?: string;
          ends_at?: string | null;
          id?: string;
          is_visible?: boolean;
          layout_id: string;
          presentation: string;
          product_id?: string | null;
          product_limit?: number;
          query_key?: string | null;
          row_span?: number;
          sort_order?: number;
          source_kind: string;
          starts_at?: string | null;
          static_media?: Json | null;
          style?: Json;
          tag_id?: string | null;
          translations?: Json;
          updated_at?: string;
        };
        Update: {
          campaign_id?: string | null;
          category_id?: string | null;
          collection_id?: string | null;
          column_span?: number;
          curator_id?: string | null;
          default_title?: string;
          ends_at?: string | null;
          id?: string;
          is_visible?: boolean;
          layout_id?: string;
          presentation?: string;
          product_id?: string | null;
          product_limit?: number;
          query_key?: string | null;
          row_span?: number;
          sort_order?: number;
          source_kind?: string;
          starts_at?: string | null;
          static_media?: Json | null;
          style?: Json;
          tag_id?: string | null;
          translations?: Json;
          updated_at?: string;
        };
        Relationships: [
          {
            foreignKeyName: "homepage_blocks_campaign_id_fkey";
            columns: ["campaign_id"];
            isOneToOne: false;
            referencedRelation: "product_campaigns";
            referencedColumns: ["id"];
          },
          {
            foreignKeyName: "homepage_blocks_category_id_fkey";
            columns: ["category_id"];
            isOneToOne: false;
            referencedRelation: "categories";
            referencedColumns: ["id"];
          },
          {
            foreignKeyName: "homepage_blocks_collection_id_fkey";
            columns: ["collection_id"];
            isOneToOne: false;
            referencedRelation: "collections";
            referencedColumns: ["id"];
          },
          {
            foreignKeyName: "homepage_blocks_curator_id_fkey";
            columns: ["curator_id"];
            isOneToOne: false;
            referencedRelation: "profiles";
            referencedColumns: ["id"];
          },
          {
            foreignKeyName: "homepage_blocks_layout_id_fkey";
            columns: ["layout_id"];
            isOneToOne: false;
            referencedRelation: "homepage_layouts";
            referencedColumns: ["id"];
          },
          {
            foreignKeyName: "homepage_blocks_product_id_fkey";
            columns: ["product_id"];
            isOneToOne: false;
            referencedRelation: "products";
            referencedColumns: ["id"];
          },
          {
            foreignKeyName: "homepage_blocks_tag_id_fkey";
            columns: ["tag_id"];
            isOneToOne: false;
            referencedRelation: "tags";
            referencedColumns: ["id"];
          },
        ];
      };
      homepage_layouts: {
        Row: {
          country_code: string | null;
          created_at: string;
          id: string;
          label: string | null;
          owner_id: string | null;
          published_at: string | null;
          published_by: string | null;
          status: string;
          updated_at: string;
        };
        Insert: {
          country_code?: string | null;
          created_at?: string;
          id?: string;
          label?: string | null;
          owner_id?: string | null;
          published_at?: string | null;
          published_by?: string | null;
          status?: string;
          updated_at?: string;
        };
        Update: {
          country_code?: string | null;
          created_at?: string;
          id?: string;
          label?: string | null;
          owner_id?: string | null;
          published_at?: string | null;
          published_by?: string | null;
          status?: string;
          updated_at?: string;
        };
        Relationships: [
          {
            foreignKeyName: "homepage_layouts_owner_id_fkey";
            columns: ["owner_id"];
            isOneToOne: false;
            referencedRelation: "profiles";
            referencedColumns: ["id"];
          },
          {
            foreignKeyName: "homepage_layouts_published_by_fkey";
            columns: ["published_by"];
            isOneToOne: false;
            referencedRelation: "profiles";
            referencedColumns: ["id"];
          },
        ];
      };
      homepage_sections: {
        Row: {
          category_id: string | null;
          collection_id: string | null;
          default_title: string;
          ends_at: string | null;
          id: string;
          is_active: boolean;
          product_limit: number;
          section_type: string;
          sort_order: number;
          starts_at: string | null;
          translations: Json;
          updated_at: string;
        };
        Insert: {
          category_id?: string | null;
          collection_id?: string | null;
          default_title: string;
          ends_at?: string | null;
          id?: string;
          is_active?: boolean;
          product_limit?: number;
          section_type: string;
          sort_order?: number;
          starts_at?: string | null;
          translations?: Json;
          updated_at?: string;
        };
        Update: {
          category_id?: string | null;
          collection_id?: string | null;
          default_title?: string;
          ends_at?: string | null;
          id?: string;
          is_active?: boolean;
          product_limit?: number;
          section_type?: string;
          sort_order?: number;
          starts_at?: string | null;
          translations?: Json;
          updated_at?: string;
        };
        Relationships: [
          {
            foreignKeyName: "homepage_sections_category_id_fkey";
            columns: ["category_id"];
            isOneToOne: false;
            referencedRelation: "categories";
            referencedColumns: ["id"];
          },
          {
            foreignKeyName: "homepage_sections_collection_id_fkey";
            columns: ["collection_id"];
            isOneToOne: false;
            referencedRelation: "collections";
            referencedColumns: ["id"];
          },
        ];
      };
      job_runs: {
        Row: {
          changed_count: number;
          created_at: string;
          cursor_state: Json | null;
          error_samples: Json;
          failed_count: number;
          finished_at: string | null;
          id: string;
          idempotency_key: string | null;
          job_name: string;
          scanned_count: number;
          skipped_count: number;
          started_at: string | null;
          status: Database["public"]["Enums"]["queue_status"];
        };
        Insert: {
          changed_count?: number;
          created_at?: string;
          cursor_state?: Json | null;
          error_samples?: Json;
          failed_count?: number;
          finished_at?: string | null;
          id?: string;
          idempotency_key?: string | null;
          job_name: string;
          scanned_count?: number;
          skipped_count?: number;
          started_at?: string | null;
          status?: Database["public"]["Enums"]["queue_status"];
        };
        Update: {
          changed_count?: number;
          created_at?: string;
          cursor_state?: Json | null;
          error_samples?: Json;
          failed_count?: number;
          finished_at?: string | null;
          id?: string;
          idempotency_key?: string | null;
          job_name?: string;
          scanned_count?: number;
          skipped_count?: number;
          started_at?: string | null;
          status?: Database["public"]["Enums"]["queue_status"];
        };
        Relationships: [];
      };
      notification_campaigns: {
        Row: {
          audience: string;
          body: string;
          created_at: string;
          created_by: string;
          delivery: Database["public"]["Enums"]["delivery_mode"];
          id: string;
          internal_path: string | null;
          recipient_count: number | null;
          sent_at: string | null;
          status: Database["public"]["Enums"]["queue_status"];
          title: string;
        };
        Insert: {
          audience: string;
          body: string;
          created_at?: string;
          created_by: string;
          delivery: Database["public"]["Enums"]["delivery_mode"];
          id?: string;
          internal_path?: string | null;
          recipient_count?: number | null;
          sent_at?: string | null;
          status?: Database["public"]["Enums"]["queue_status"];
          title: string;
        };
        Update: {
          audience?: string;
          body?: string;
          created_at?: string;
          created_by?: string;
          delivery?: Database["public"]["Enums"]["delivery_mode"];
          id?: string;
          internal_path?: string | null;
          recipient_count?: number | null;
          sent_at?: string | null;
          status?: Database["public"]["Enums"]["queue_status"];
          title?: string;
        };
        Relationships: [
          {
            foreignKeyName: "notification_campaigns_created_by_fkey";
            columns: ["created_by"];
            isOneToOne: false;
            referencedRelation: "profiles";
            referencedColumns: ["id"];
          },
        ];
      };
      notifications: {
        Row: {
          body: string;
          created_at: string;
          deduplication_key: string | null;
          device_error: string | null;
          device_status: string | null;
          id: string;
          internal_path: string | null;
          kind: string;
          read_at: string | null;
          title: string;
          user_id: string;
        };
        Insert: {
          body: string;
          created_at?: string;
          deduplication_key?: string | null;
          device_error?: string | null;
          device_status?: string | null;
          id?: string;
          internal_path?: string | null;
          kind: string;
          read_at?: string | null;
          title: string;
          user_id: string;
        };
        Update: {
          body?: string;
          created_at?: string;
          deduplication_key?: string | null;
          device_error?: string | null;
          device_status?: string | null;
          id?: string;
          internal_path?: string | null;
          kind?: string;
          read_at?: string | null;
          title?: string;
          user_id?: string;
        };
        Relationships: [
          {
            foreignKeyName: "notifications_user_id_fkey";
            columns: ["user_id"];
            isOneToOne: false;
            referencedRelation: "profiles";
            referencedColumns: ["id"];
          },
        ];
      };
      page_events: {
        Row: {
          anonymous_session_id: string | null;
          entity_id: string | null;
          id: number;
          idempotency_key: string;
          occurred_at: string;
          page_kind: string;
          user_id: string | null;
        };
        Insert: {
          anonymous_session_id?: string | null;
          entity_id?: string | null;
          id?: never;
          idempotency_key: string;
          occurred_at?: string;
          page_kind: string;
          user_id?: string | null;
        };
        Update: {
          anonymous_session_id?: string | null;
          entity_id?: string | null;
          id?: never;
          idempotency_key?: string;
          occurred_at?: string;
          page_kind?: string;
          user_id?: string | null;
        };
        Relationships: [
          {
            foreignKeyName: "page_events_user_id_fkey";
            columns: ["user_id"];
            isOneToOne: false;
            referencedRelation: "profiles";
            referencedColumns: ["id"];
          },
        ];
      };
      product_campaign_items: {
        Row: {
          added_at: string;
          campaign_id: string;
          product_id: string;
          sort_order: number;
        };
        Insert: {
          added_at?: string;
          campaign_id: string;
          product_id: string;
          sort_order?: number;
        };
        Update: {
          added_at?: string;
          campaign_id?: string;
          product_id?: string;
          sort_order?: number;
        };
        Relationships: [
          {
            foreignKeyName: "product_campaign_items_campaign_id_fkey";
            columns: ["campaign_id"];
            isOneToOne: false;
            referencedRelation: "product_campaigns";
            referencedColumns: ["id"];
          },
          {
            foreignKeyName: "product_campaign_items_product_id_fkey";
            columns: ["product_id"];
            isOneToOne: false;
            referencedRelation: "products";
            referencedColumns: ["id"];
          },
        ];
      };
      product_campaigns: {
        Row: {
          approved_by: string | null;
          archived_at: string | null;
          created_at: string;
          default_description: string;
          default_title: string;
          ends_at: string | null;
          id: string;
          owner_id: string;
          published_at: string | null;
          slug: string;
          starts_at: string | null;
          status: Database["public"]["Enums"]["campaign_status"];
          translations: Json;
          updated_at: string;
        };
        Insert: {
          approved_by?: string | null;
          archived_at?: string | null;
          created_at?: string;
          default_description?: string;
          default_title: string;
          ends_at?: string | null;
          id?: string;
          owner_id: string;
          published_at?: string | null;
          slug: string;
          starts_at?: string | null;
          status?: Database["public"]["Enums"]["campaign_status"];
          translations?: Json;
          updated_at?: string;
        };
        Update: {
          approved_by?: string | null;
          archived_at?: string | null;
          created_at?: string;
          default_description?: string;
          default_title?: string;
          ends_at?: string | null;
          id?: string;
          owner_id?: string;
          published_at?: string | null;
          slug?: string;
          starts_at?: string | null;
          status?: Database["public"]["Enums"]["campaign_status"];
          translations?: Json;
          updated_at?: string;
        };
        Relationships: [
          {
            foreignKeyName: "product_campaigns_approved_by_fkey";
            columns: ["approved_by"];
            isOneToOne: false;
            referencedRelation: "profiles";
            referencedColumns: ["id"];
          },
          {
            foreignKeyName: "product_campaigns_owner_id_fkey";
            columns: ["owner_id"];
            isOneToOne: false;
            referencedRelation: "profiles";
            referencedColumns: ["id"];
          },
        ];
      };
      product_events: {
        Row: {
          anonymous_session_id: string | null;
          campaign_id: string | null;
          country_code: string | null;
          currency_code: string | null;
          event_type: Database["public"]["Enums"]["product_event_type"];
          id: number;
          idempotency_key: string;
          occurred_at: string;
          placement: string | null;
          product_id: string;
          user_id: string | null;
        };
        Insert: {
          anonymous_session_id?: string | null;
          campaign_id?: string | null;
          country_code?: string | null;
          currency_code?: string | null;
          event_type: Database["public"]["Enums"]["product_event_type"];
          id?: never;
          idempotency_key: string;
          occurred_at?: string;
          placement?: string | null;
          product_id: string;
          user_id?: string | null;
        };
        Update: {
          anonymous_session_id?: string | null;
          campaign_id?: string | null;
          country_code?: string | null;
          currency_code?: string | null;
          event_type?: Database["public"]["Enums"]["product_event_type"];
          id?: never;
          idempotency_key?: string;
          occurred_at?: string;
          placement?: string | null;
          product_id?: string;
          user_id?: string | null;
        };
        Relationships: [
          {
            foreignKeyName: "product_events_campaign_id_fkey";
            columns: ["campaign_id"];
            isOneToOne: false;
            referencedRelation: "product_campaigns";
            referencedColumns: ["id"];
          },
          {
            foreignKeyName: "product_events_product_id_fkey";
            columns: ["product_id"];
            isOneToOne: false;
            referencedRelation: "products";
            referencedColumns: ["id"];
          },
          {
            foreignKeyName: "product_events_user_id_fkey";
            columns: ["user_id"];
            isOneToOne: false;
            referencedRelation: "profiles";
            referencedColumns: ["id"];
          },
        ];
      };
      product_live_cache: {
        Row: {
          country_code: string;
          currency_code: string;
          expires_at: string;
          observed_at: string;
          payload: Json;
          product_id: string;
        };
        Insert: {
          country_code: string;
          currency_code: string;
          expires_at: string;
          observed_at: string;
          payload: Json;
          product_id: string;
        };
        Update: {
          country_code?: string;
          currency_code?: string;
          expires_at?: string;
          observed_at?: string;
          payload?: Json;
          product_id?: string;
        };
        Relationships: [
          {
            foreignKeyName: "product_live_cache_product_id_fkey";
            columns: ["product_id"];
            isOneToOne: false;
            referencedRelation: "products";
            referencedColumns: ["id"];
          },
        ];
      };
      product_media: {
        Row: {
          created_at: string;
          crop_metadata: Json;
          id: string;
          is_hero: boolean;
          is_hidden: boolean;
          media_type: string;
          product_id: string;
          provenance: Json;
          sort_order: number;
          source_url: string | null;
          storage_path: string | null;
        };
        Insert: {
          created_at?: string;
          crop_metadata?: Json;
          id?: string;
          is_hero?: boolean;
          is_hidden?: boolean;
          media_type?: string;
          product_id: string;
          provenance?: Json;
          sort_order?: number;
          source_url?: string | null;
          storage_path?: string | null;
        };
        Update: {
          created_at?: string;
          crop_metadata?: Json;
          id?: string;
          is_hero?: boolean;
          is_hidden?: boolean;
          media_type?: string;
          product_id?: string;
          provenance?: Json;
          sort_order?: number;
          source_url?: string | null;
          storage_path?: string | null;
        };
        Relationships: [
          {
            foreignKeyName: "product_media_product_id_fkey";
            columns: ["product_id"];
            isOneToOne: false;
            referencedRelation: "products";
            referencedColumns: ["id"];
          },
        ];
      };
      product_revisions: {
        Row: {
          actor_id: string | null;
          created_at: string;
          id: number;
          product_id: string;
          revision: number;
          snapshot: Json;
        };
        Insert: {
          actor_id?: string | null;
          created_at?: string;
          id?: never;
          product_id: string;
          revision: number;
          snapshot: Json;
        };
        Update: {
          actor_id?: string | null;
          created_at?: string;
          id?: never;
          product_id?: string;
          revision?: number;
          snapshot?: Json;
        };
        Relationships: [
          {
            foreignKeyName: "product_revisions_actor_id_fkey";
            columns: ["actor_id"];
            isOneToOne: false;
            referencedRelation: "profiles";
            referencedColumns: ["id"];
          },
          {
            foreignKeyName: "product_revisions_product_id_fkey";
            columns: ["product_id"];
            isOneToOne: false;
            referencedRelation: "products";
            referencedColumns: ["id"];
          },
        ];
      };
      product_specs: {
        Row: {
          canonical_value: Json;
          field_id: string;
          product_id: string;
          updated_at: string;
        };
        Insert: {
          canonical_value: Json;
          field_id: string;
          product_id: string;
          updated_at?: string;
        };
        Update: {
          canonical_value?: Json;
          field_id?: string;
          product_id?: string;
          updated_at?: string;
        };
        Relationships: [
          {
            foreignKeyName: "product_specs_field_id_fkey";
            columns: ["field_id"];
            isOneToOne: false;
            referencedRelation: "template_fields";
            referencedColumns: ["id"];
          },
          {
            foreignKeyName: "product_specs_product_id_fkey";
            columns: ["product_id"];
            isOneToOne: false;
            referencedRelation: "products";
            referencedColumns: ["id"];
          },
        ];
      };
      product_tags: {
        Row: {
          product_id: string;
          tag_id: string;
        };
        Insert: {
          product_id: string;
          tag_id: string;
        };
        Update: {
          product_id?: string;
          tag_id?: string;
        };
        Relationships: [
          {
            foreignKeyName: "product_tags_product_id_fkey";
            columns: ["product_id"];
            isOneToOne: false;
            referencedRelation: "products";
            referencedColumns: ["id"];
          },
          {
            foreignKeyName: "product_tags_tag_id_fkey";
            columns: ["tag_id"];
            isOneToOne: false;
            referencedRelation: "tags";
            referencedColumns: ["id"];
          },
        ];
      };
      product_translations: {
        Row: {
          cons: Json;
          description: string;
          editorial_reason: string;
          language_code: string;
          product_id: string;
          pros: Json;
          title: string;
          updated_at: string;
          use_cases: Json;
        };
        Insert: {
          cons?: Json;
          description?: string;
          editorial_reason?: string;
          language_code: string;
          product_id: string;
          pros?: Json;
          title: string;
          updated_at?: string;
          use_cases?: Json;
        };
        Update: {
          cons?: Json;
          description?: string;
          editorial_reason?: string;
          language_code?: string;
          product_id?: string;
          pros?: Json;
          title?: string;
          updated_at?: string;
          use_cases?: Json;
        };
        Relationships: [
          {
            foreignKeyName: "product_translations_product_id_fkey";
            columns: ["product_id"];
            isOneToOne: false;
            referencedRelation: "products";
            referencedColumns: ["id"];
          },
        ];
      };
      product_variants: {
        Row: {
          default_label: string;
          id: string;
          image_url: string | null;
          is_available: boolean | null;
          price_amount: number | null;
          price_currency: string | null;
          product_id: string;
          sort_order: number;
          source_metadata: Json;
          source_variant_id: string | null;
          translated_labels: Json;
        };
        Insert: {
          default_label: string;
          id?: string;
          image_url?: string | null;
          is_available?: boolean | null;
          price_amount?: number | null;
          price_currency?: string | null;
          product_id: string;
          sort_order?: number;
          source_metadata?: Json;
          source_variant_id?: string | null;
          translated_labels?: Json;
        };
        Update: {
          default_label?: string;
          id?: string;
          image_url?: string | null;
          is_available?: boolean | null;
          price_amount?: number | null;
          price_currency?: string | null;
          product_id?: string;
          sort_order?: number;
          source_metadata?: Json;
          source_variant_id?: string | null;
          translated_labels?: Json;
        };
        Relationships: [
          {
            foreignKeyName: "product_variants_product_id_fkey";
            columns: ["product_id"];
            isOneToOne: false;
            referencedRelation: "products";
            referencedColumns: ["id"];
          },
        ];
      };
      product_watchlist_deliveries: {
        Row: {
          change_key: string;
          change_payload: Json;
          delivered_at: string;
          id: string;
          item_id: string;
          notification_id: string | null;
        };
        Insert: {
          change_key: string;
          change_payload: Json;
          delivered_at?: string;
          id?: string;
          item_id: string;
          notification_id?: string | null;
        };
        Update: {
          change_key?: string;
          change_payload?: Json;
          delivered_at?: string;
          id?: string;
          item_id?: string;
          notification_id?: string | null;
        };
        Relationships: [
          {
            foreignKeyName: "product_watchlist_deliveries_item_id_fkey";
            columns: ["item_id"];
            isOneToOne: false;
            referencedRelation: "product_watchlist_items";
            referencedColumns: ["id"];
          },
          {
            foreignKeyName: "product_watchlist_deliveries_notification_id_fkey";
            columns: ["notification_id"];
            isOneToOne: false;
            referencedRelation: "notifications";
            referencedColumns: ["id"];
          },
        ];
      };
      product_watchlist_items: {
        Row: {
          baseline: Json;
          category_id: string | null;
          created_at: string;
          id: string;
          product_id: string | null;
          watchlist_id: string;
        };
        Insert: {
          baseline?: Json;
          category_id?: string | null;
          created_at?: string;
          id?: string;
          product_id?: string | null;
          watchlist_id: string;
        };
        Update: {
          baseline?: Json;
          category_id?: string | null;
          created_at?: string;
          id?: string;
          product_id?: string | null;
          watchlist_id?: string;
        };
        Relationships: [
          {
            foreignKeyName: "product_watchlist_items_category_id_fkey";
            columns: ["category_id"];
            isOneToOne: false;
            referencedRelation: "categories";
            referencedColumns: ["id"];
          },
          {
            foreignKeyName: "product_watchlist_items_product_id_fkey";
            columns: ["product_id"];
            isOneToOne: false;
            referencedRelation: "products";
            referencedColumns: ["id"];
          },
          {
            foreignKeyName: "product_watchlist_items_watchlist_id_fkey";
            columns: ["watchlist_id"];
            isOneToOne: false;
            referencedRelation: "product_watchlists";
            referencedColumns: ["id"];
          },
        ];
      };
      product_watchlists: {
        Row: {
          created_at: string;
          id: string;
          is_active: boolean;
          last_checked_at: string | null;
          name: string;
          next_check_at: string;
          updated_at: string;
          user_id: string;
        };
        Insert: {
          created_at?: string;
          id?: string;
          is_active?: boolean;
          last_checked_at?: string | null;
          name: string;
          next_check_at?: string;
          updated_at?: string;
          user_id: string;
        };
        Update: {
          created_at?: string;
          id?: string;
          is_active?: boolean;
          last_checked_at?: string | null;
          name?: string;
          next_check_at?: string;
          updated_at?: string;
          user_id?: string;
        };
        Relationships: [
          {
            foreignKeyName: "product_watchlists_user_id_fkey";
            columns: ["user_id"];
            isOneToOne: false;
            referencedRelation: "profiles";
            referencedColumns: ["id"];
          },
        ];
      };
      products: {
        Row: {
          admin_rating_override: number | null;
          admin_rating_reason: string | null;
          ali_change_diff: Json | null;
          ali_product_id: string;
          approved_at: string | null;
          avg_evaluation_rating: number | null;
          category_id: string;
          cons: Json;
          created_at: string;
          curator_rating: number | null;
          description_ar: string;
          discovery_score: number;
          editor_revision: number;
          editorial_reason_ar: string;
          evaluation_count: number | null;
          id: string;
          is_discovery_pinned: boolean;
          orders_30d: number | null;
          owner_id: string;
          positive_feedback_percent: number | null;
          price_amount: number | null;
          price_currency: string | null;
          price_display: Database["public"]["Enums"]["price_display_mode"];
          price_variant_id: string | null;
          pros: Json;
          rejected_at: string | null;
          rejection_note: string | null;
          slug: string;
          snapshot_has_drift: boolean;
          source_category: string | null;
          source_shop_name: string | null;
          source_url: string;
          status: Database["public"]["Enums"]["product_status"];
          submitted_at: string | null;
          template_id: string | null;
          title_ar: string;
          updated_at: string;
          use_cases: Json;
          variant_price_high: number | null;
          variant_price_low: number | null;
        };
        Insert: {
          admin_rating_override?: number | null;
          admin_rating_reason?: string | null;
          ali_change_diff?: Json | null;
          ali_product_id: string;
          approved_at?: string | null;
          avg_evaluation_rating?: number | null;
          category_id: string;
          cons?: Json;
          created_at?: string;
          curator_rating?: number | null;
          description_ar?: string;
          discovery_score?: number;
          editor_revision?: number;
          editorial_reason_ar?: string;
          evaluation_count?: number | null;
          id?: string;
          is_discovery_pinned?: boolean;
          orders_30d?: number | null;
          owner_id: string;
          positive_feedback_percent?: number | null;
          price_amount?: number | null;
          price_currency?: string | null;
          price_display?: Database["public"]["Enums"]["price_display_mode"];
          price_variant_id?: string | null;
          pros?: Json;
          rejected_at?: string | null;
          rejection_note?: string | null;
          slug: string;
          snapshot_has_drift?: boolean;
          source_category?: string | null;
          source_shop_name?: string | null;
          source_url: string;
          status?: Database["public"]["Enums"]["product_status"];
          submitted_at?: string | null;
          template_id?: string | null;
          title_ar: string;
          updated_at?: string;
          use_cases?: Json;
          variant_price_high?: number | null;
          variant_price_low?: number | null;
        };
        Update: {
          admin_rating_override?: number | null;
          admin_rating_reason?: string | null;
          ali_change_diff?: Json | null;
          ali_product_id?: string;
          approved_at?: string | null;
          avg_evaluation_rating?: number | null;
          category_id?: string;
          cons?: Json;
          created_at?: string;
          curator_rating?: number | null;
          description_ar?: string;
          discovery_score?: number;
          editor_revision?: number;
          editorial_reason_ar?: string;
          evaluation_count?: number | null;
          id?: string;
          is_discovery_pinned?: boolean;
          orders_30d?: number | null;
          owner_id?: string;
          positive_feedback_percent?: number | null;
          price_amount?: number | null;
          price_currency?: string | null;
          price_display?: Database["public"]["Enums"]["price_display_mode"];
          price_variant_id?: string | null;
          pros?: Json;
          rejected_at?: string | null;
          rejection_note?: string | null;
          slug?: string;
          snapshot_has_drift?: boolean;
          source_category?: string | null;
          source_shop_name?: string | null;
          source_url?: string;
          status?: Database["public"]["Enums"]["product_status"];
          submitted_at?: string | null;
          template_id?: string | null;
          title_ar?: string;
          updated_at?: string;
          use_cases?: Json;
          variant_price_high?: number | null;
          variant_price_low?: number | null;
        };
        Relationships: [
          {
            foreignKeyName: "products_category_id_fkey";
            columns: ["category_id"];
            isOneToOne: false;
            referencedRelation: "categories";
            referencedColumns: ["id"];
          },
          {
            foreignKeyName: "products_owner_id_fkey";
            columns: ["owner_id"];
            isOneToOne: false;
            referencedRelation: "profiles";
            referencedColumns: ["id"];
          },
          {
            foreignKeyName: "products_price_variant_id_fkey";
            columns: ["price_variant_id"];
            isOneToOne: false;
            referencedRelation: "product_variants";
            referencedColumns: ["id"];
          },
          {
            foreignKeyName: "products_template_id_fkey";
            columns: ["template_id"];
            isOneToOne: false;
            referencedRelation: "templates";
            referencedColumns: ["id"];
          },
        ];
      };
      profiles: {
        Row: {
          avatar_url: string | null;
          bio: string | null;
          created_at: string;
          display_name: string;
          id: string;
          is_active: boolean;
          is_public: boolean;
          preferred_country: string;
          preferred_currency: string;
          preferred_language: string;
          role: Database["public"]["Enums"]["app_role"];
          updated_at: string;
        };
        Insert: {
          avatar_url?: string | null;
          bio?: string | null;
          created_at?: string;
          display_name?: string;
          id: string;
          is_active?: boolean;
          is_public?: boolean;
          preferred_country?: string;
          preferred_currency?: string;
          preferred_language?: string;
          role?: Database["public"]["Enums"]["app_role"];
          updated_at?: string;
        };
        Update: {
          avatar_url?: string | null;
          bio?: string | null;
          created_at?: string;
          display_name?: string;
          id?: string;
          is_active?: boolean;
          is_public?: boolean;
          preferred_country?: string;
          preferred_currency?: string;
          preferred_language?: string;
          role?: Database["public"]["Enums"]["app_role"];
          updated_at?: string;
        };
        Relationships: [];
      };
      push_tokens: {
        Row: {
          created_at: string;
          id: string;
          invalidated_at: string | null;
          is_active: boolean;
          last_seen_at: string;
          platform: string;
          token: string;
          user_id: string;
        };
        Insert: {
          created_at?: string;
          id?: string;
          invalidated_at?: string | null;
          is_active?: boolean;
          last_seen_at?: string;
          platform: string;
          token: string;
          user_id: string;
        };
        Update: {
          created_at?: string;
          id?: string;
          invalidated_at?: string | null;
          is_active?: boolean;
          last_seen_at?: string;
          platform?: string;
          token?: string;
          user_id?: string;
        };
        Relationships: [
          {
            foreignKeyName: "push_tokens_user_id_fkey";
            columns: ["user_id"];
            isOneToOne: false;
            referencedRelation: "profiles";
            referencedColumns: ["id"];
          },
        ];
      };
      saved_products: {
        Row: {
          created_at: string;
          product_id: string;
          user_id: string;
        };
        Insert: {
          created_at?: string;
          product_id: string;
          user_id: string;
        };
        Update: {
          created_at?: string;
          product_id?: string;
          user_id?: string;
        };
        Relationships: [
          {
            foreignKeyName: "saved_products_product_id_fkey";
            columns: ["product_id"];
            isOneToOne: false;
            referencedRelation: "products";
            referencedColumns: ["id"];
          },
          {
            foreignKeyName: "saved_products_user_id_fkey";
            columns: ["user_id"];
            isOneToOne: false;
            referencedRelation: "profiles";
            referencedColumns: ["id"];
          },
        ];
      };
      saved_search_deliveries: {
        Row: {
          delivered_at: string;
          notification_id: string | null;
          product_id: string;
          saved_search_id: string;
        };
        Insert: {
          delivered_at?: string;
          notification_id?: string | null;
          product_id: string;
          saved_search_id: string;
        };
        Update: {
          delivered_at?: string;
          notification_id?: string | null;
          product_id?: string;
          saved_search_id?: string;
        };
        Relationships: [
          {
            foreignKeyName: "saved_search_deliveries_notification_id_fkey";
            columns: ["notification_id"];
            isOneToOne: false;
            referencedRelation: "notifications";
            referencedColumns: ["id"];
          },
          {
            foreignKeyName: "saved_search_deliveries_product_id_fkey";
            columns: ["product_id"];
            isOneToOne: false;
            referencedRelation: "products";
            referencedColumns: ["id"];
          },
          {
            foreignKeyName: "saved_search_deliveries_saved_search_id_fkey";
            columns: ["saved_search_id"];
            isOneToOne: false;
            referencedRelation: "saved_searches";
            referencedColumns: ["id"];
          },
        ];
      };
      saved_searches: {
        Row: {
          country_code: string;
          created_at: string;
          currency_code: string;
          delivery: Database["public"]["Enums"]["delivery_mode"];
          digest_interval_hours: number;
          filters: Json;
          id: string;
          is_active: boolean;
          last_evaluated_at: string | null;
          name: string;
          next_evaluation_at: string;
          query: string | null;
          sort_key: string;
          updated_at: string;
          user_id: string;
        };
        Insert: {
          country_code: string;
          created_at?: string;
          currency_code: string;
          delivery?: Database["public"]["Enums"]["delivery_mode"];
          digest_interval_hours?: number;
          filters?: Json;
          id?: string;
          is_active?: boolean;
          last_evaluated_at?: string | null;
          name: string;
          next_evaluation_at?: string;
          query?: string | null;
          sort_key?: string;
          updated_at?: string;
          user_id: string;
        };
        Update: {
          country_code?: string;
          created_at?: string;
          currency_code?: string;
          delivery?: Database["public"]["Enums"]["delivery_mode"];
          digest_interval_hours?: number;
          filters?: Json;
          id?: string;
          is_active?: boolean;
          last_evaluated_at?: string | null;
          name?: string;
          next_evaluation_at?: string;
          query?: string | null;
          sort_key?: string;
          updated_at?: string;
          user_id?: string;
        };
        Relationships: [
          {
            foreignKeyName: "saved_searches_user_id_fkey";
            columns: ["user_id"];
            isOneToOne: false;
            referencedRelation: "profiles";
            referencedColumns: ["id"];
          },
        ];
      };
      smart_match_cache: {
        Row: {
          country_code: string;
          expires_at: string;
          observed_at: string;
          payload: Json;
          product_id: string;
        };
        Insert: {
          country_code: string;
          expires_at: string;
          observed_at: string;
          payload: Json;
          product_id: string;
        };
        Update: {
          country_code?: string;
          expires_at?: string;
          observed_at?: string;
          payload?: Json;
          product_id?: string;
        };
        Relationships: [
          {
            foreignKeyName: "smart_match_cache_product_id_fkey";
            columns: ["product_id"];
            isOneToOne: false;
            referencedRelation: "products";
            referencedColumns: ["id"];
          },
        ];
      };
      tags: {
        Row: {
          created_at: string;
          default_name: string;
          id: string;
          slug: string;
          translations: Json;
        };
        Insert: {
          created_at?: string;
          default_name: string;
          id?: string;
          slug: string;
          translations?: Json;
        };
        Update: {
          created_at?: string;
          default_name?: string;
          id?: string;
          slug?: string;
          translations?: Json;
        };
        Relationships: [];
      };
      template_field_translations: {
        Row: {
          field_id: string;
          label: string;
          language_code: string;
          option_labels: Json;
          placeholder: string | null;
        };
        Insert: {
          field_id: string;
          label: string;
          language_code: string;
          option_labels?: Json;
          placeholder?: string | null;
        };
        Update: {
          field_id?: string;
          label?: string;
          language_code?: string;
          option_labels?: Json;
          placeholder?: string | null;
        };
        Relationships: [
          {
            foreignKeyName: "template_field_translations_field_id_fkey";
            columns: ["field_id"];
            isOneToOne: false;
            referencedRelation: "template_fields";
            referencedColumns: ["id"];
          },
        ];
      };
      template_fields: {
        Row: {
          canonical_options: Json;
          created_at: string;
          default_label: string;
          default_placeholder: string | null;
          field_key: string;
          field_type: Database["public"]["Enums"]["template_field_type"];
          id: string;
          is_critical: boolean;
          is_filterable: boolean;
          is_required: boolean;
          sort_order: number;
          template_id: string;
          unit: string | null;
          updated_at: string;
        };
        Insert: {
          canonical_options?: Json;
          created_at?: string;
          default_label: string;
          default_placeholder?: string | null;
          field_key: string;
          field_type: Database["public"]["Enums"]["template_field_type"];
          id?: string;
          is_critical?: boolean;
          is_filterable?: boolean;
          is_required?: boolean;
          sort_order?: number;
          template_id: string;
          unit?: string | null;
          updated_at?: string;
        };
        Update: {
          canonical_options?: Json;
          created_at?: string;
          default_label?: string;
          default_placeholder?: string | null;
          field_key?: string;
          field_type?: Database["public"]["Enums"]["template_field_type"];
          id?: string;
          is_critical?: boolean;
          is_filterable?: boolean;
          is_required?: boolean;
          sort_order?: number;
          template_id?: string;
          unit?: string | null;
          updated_at?: string;
        };
        Relationships: [
          {
            foreignKeyName: "template_fields_template_id_fkey";
            columns: ["template_id"];
            isOneToOne: false;
            referencedRelation: "templates";
            referencedColumns: ["id"];
          },
        ];
      };
      template_translations: {
        Row: {
          language_code: string;
          name: string;
          template_id: string;
        };
        Insert: {
          language_code: string;
          name: string;
          template_id: string;
        };
        Update: {
          language_code?: string;
          name?: string;
          template_id?: string;
        };
        Relationships: [
          {
            foreignKeyName: "template_translations_template_id_fkey";
            columns: ["template_id"];
            isOneToOne: false;
            referencedRelation: "templates";
            referencedColumns: ["id"];
          },
        ];
      };
      templates: {
        Row: {
          archived_at: string | null;
          category_id: string;
          created_at: string;
          default_name: string;
          id: string;
          is_active: boolean;
          updated_at: string;
          version: number;
        };
        Insert: {
          archived_at?: string | null;
          category_id: string;
          created_at?: string;
          default_name: string;
          id?: string;
          is_active?: boolean;
          updated_at?: string;
          version?: number;
        };
        Update: {
          archived_at?: string | null;
          category_id?: string;
          created_at?: string;
          default_name?: string;
          id?: string;
          is_active?: boolean;
          updated_at?: string;
          version?: number;
        };
        Relationships: [
          {
            foreignKeyName: "templates_category_id_fkey";
            columns: ["category_id"];
            isOneToOne: false;
            referencedRelation: "categories";
            referencedColumns: ["id"];
          },
        ];
      };
      translation_runs: {
        Row: {
          created_at: string;
          error_samples: Json;
          failure_count: number;
          fallback_used: boolean;
          finished_at: string | null;
          id: string;
          provider_name: string | null;
          requested_by: string;
          scope: string;
          started_at: string | null;
          status: Database["public"]["Enums"]["queue_status"];
          success_count: number;
          target_language: string;
          total_count: number;
        };
        Insert: {
          created_at?: string;
          error_samples?: Json;
          failure_count?: number;
          fallback_used?: boolean;
          finished_at?: string | null;
          id?: string;
          provider_name?: string | null;
          requested_by: string;
          scope: string;
          started_at?: string | null;
          status?: Database["public"]["Enums"]["queue_status"];
          success_count?: number;
          target_language: string;
          total_count?: number;
        };
        Update: {
          created_at?: string;
          error_samples?: Json;
          failure_count?: number;
          fallback_used?: boolean;
          finished_at?: string | null;
          id?: string;
          provider_name?: string | null;
          requested_by?: string;
          scope?: string;
          started_at?: string | null;
          status?: Database["public"]["Enums"]["queue_status"];
          success_count?: number;
          target_language?: string;
          total_count?: number;
        };
        Relationships: [
          {
            foreignKeyName: "translation_runs_requested_by_fkey";
            columns: ["requested_by"];
            isOneToOne: false;
            referencedRelation: "profiles";
            referencedColumns: ["id"];
          },
        ];
      };
      ui_translations: {
        Row: {
          language_code: string;
          string_key: string;
          updated_at: string;
          value: string;
        };
        Insert: {
          language_code: string;
          string_key: string;
          updated_at?: string;
          value: string;
        };
        Update: {
          language_code?: string;
          string_key?: string;
          updated_at?: string;
          value?: string;
        };
        Relationships: [];
      };
    };
    Views: {
      [_ in never]: never;
    };
    Functions: {
      admin_analytics_countries: {
        Args: { p_country?: string; p_days?: number; p_limit?: number };
        Returns: Json;
      };
      admin_analytics_products: {
        Args: {
          p_category_id?: string;
          p_days?: number;
          p_growth_period?: string;
          p_limit?: number;
          p_max_price?: number;
          p_min_growth?: number;
          p_min_orders?: number;
          p_min_price?: number;
          p_offset?: number;
          p_sort?: string;
          p_status?: string;
          p_subcategory_id?: string;
        };
        Returns: Json;
      };
      admin_catalog_overview: { Args: never; Returns: Json };
      admin_product_confidence: {
        Args: { p_product_id: string };
        Returns: Json;
      };
      admin_product_history: {
        Args: { p_days?: number; p_product_id: string };
        Returns: Json;
      };
      admin_stats: { Args: { p_days?: number }; Returns: Json };
      affiliate_earnings: { Args: { p_days?: number }; Returns: Json };
      affiliate_funnel: { Args: { p_days?: number }; Returns: Json };
      analytics_report_subscription: { Args: never; Returns: Json };
      campaign_performance: {
        Args: { p_campaign_id: string; p_days?: number };
        Returns: Json;
      };
      campaign_public_locale: {
        Args: {
          p_campaign_slug: string;
          p_currency_code?: string;
          p_language_code?: string;
          p_limit?: number;
          p_offset?: number;
        };
        Returns: Json;
      };
      cancel_analytics_report_subscription: { Args: never; Returns: Json };
      catalog_search_locale: {
        Args: {
          p_category_slug?: string;
          p_currency_code?: string;
          p_language_code?: string;
          p_limit?: number;
          p_max_price?: number;
          p_min_curator_rating?: number;
          p_min_price?: number;
          p_offset?: number;
          p_query?: string;
          p_sort?: string;
          p_tag_slug?: string;
        };
        Returns: Json;
      };
      category_facets_locale: {
        Args: {
          p_category_slug: string;
          p_currency_code?: string;
          p_language_code?: string;
          p_limit?: number;
          p_offset?: number;
        };
        Returns: Json;
      };
      clear_provider_key: {
        Args: { p_provider_kind: string };
        Returns: undefined;
      };
      collection_public_locale: {
        Args: {
          p_collection_slug: string;
          p_currency_code?: string;
          p_language_code?: string;
          p_limit?: number;
          p_offset?: number;
        };
        Returns: Json;
      };
      create_product_draft: {
        Args: {
          p_ali_product_id: string;
          p_avg_evaluation_rating?: number;
          p_category_id: string;
          p_description_ar?: string;
          p_evaluation_count?: number;
          p_media?: Json;
          p_orders_30d?: number;
          p_positive_feedback_percent?: number;
          p_price_amount?: number;
          p_price_currency?: string;
          p_slug: string;
          p_source_payload?: Json;
          p_source_url: string;
          p_template_id: string;
          p_title_ar: string;
          p_variants?: Json;
        };
        Returns: {
          admin_rating_override: number | null;
          admin_rating_reason: string | null;
          ali_change_diff: Json | null;
          ali_product_id: string;
          approved_at: string | null;
          avg_evaluation_rating: number | null;
          category_id: string;
          cons: Json;
          created_at: string;
          curator_rating: number | null;
          description_ar: string;
          discovery_score: number;
          editor_revision: number;
          editorial_reason_ar: string;
          evaluation_count: number | null;
          id: string;
          is_discovery_pinned: boolean;
          orders_30d: number | null;
          owner_id: string;
          positive_feedback_percent: number | null;
          price_amount: number | null;
          price_currency: string | null;
          price_display: Database["public"]["Enums"]["price_display_mode"];
          price_variant_id: string | null;
          pros: Json;
          rejected_at: string | null;
          rejection_note: string | null;
          slug: string;
          snapshot_has_drift: boolean;
          source_category: string | null;
          source_shop_name: string | null;
          source_url: string;
          status: Database["public"]["Enums"]["product_status"];
          submitted_at: string | null;
          template_id: string | null;
          title_ar: string;
          updated_at: string;
          use_cases: Json;
          variant_price_high: number | null;
          variant_price_low: number | null;
        };
        SetofOptions: {
          from: "*";
          to: "products";
          isOneToOne: true;
          isSetofReturn: false;
        };
      };
      curator_metrics: { Args: { p_days?: number }; Returns: Json };
      curator_performance: {
        Args: { p_curator_id?: string; p_days?: number };
        Returns: Json;
      };
      curator_product_stats: { Args: { p_days?: number }; Returns: Json };
      curator_public: {
        Args: {
          p_curator_id: string;
          p_currency_code?: string;
          p_language_code?: string;
          p_limit?: number;
          p_offset?: number;
        };
        Returns: Json;
      };
      delete_product: { Args: { p_product_id: string }; Returns: undefined };
      following_feed_locale: {
        Args: {
          p_currency_code?: string;
          p_language_code?: string;
          p_limit?: number;
          p_offset?: number;
        };
        Returns: Json;
      };
      home_sections_locale: {
        Args: {
          p_country_code?: string;
          p_currency_code?: string;
          p_language_code?: string;
          p_layout_id?: string;
        };
        Returns: Json;
      };
      log_page_event_context: {
        Args: {
          p_anonymous_session_id?: string;
          p_entity_id?: string;
          p_idempotency_key: string;
          p_page_kind: string;
        };
        Returns: number;
      };
      log_product_event_context: {
        Args: {
          p_anonymous_session_id?: string;
          p_campaign_id?: string;
          p_country_code?: string;
          p_currency_code?: string;
          p_event_type: Database["public"]["Enums"]["product_event_type"];
          p_idempotency_key: string;
          p_placement?: string;
          p_product_id: string;
        };
        Returns: number;
      };
      merge_guest_saved_products: {
        Args: { p_product_ids: string[] };
        Returns: number;
      };
      opportunity_leaderboard: {
        Args: { p_country?: string; p_currency?: string; p_limit?: number };
        Returns: Json;
      };
      override_curator_rating: {
        Args: { p_product_id: string; p_rating: number; p_rationale: string };
        Returns: {
          admin_rating_override: number | null;
          admin_rating_reason: string | null;
          ali_change_diff: Json | null;
          ali_product_id: string;
          approved_at: string | null;
          avg_evaluation_rating: number | null;
          category_id: string;
          cons: Json;
          created_at: string;
          curator_rating: number | null;
          description_ar: string;
          discovery_score: number;
          editor_revision: number;
          editorial_reason_ar: string;
          evaluation_count: number | null;
          id: string;
          is_discovery_pinned: boolean;
          orders_30d: number | null;
          owner_id: string;
          positive_feedback_percent: number | null;
          price_amount: number | null;
          price_currency: string | null;
          price_display: Database["public"]["Enums"]["price_display_mode"];
          price_variant_id: string | null;
          pros: Json;
          rejected_at: string | null;
          rejection_note: string | null;
          slug: string;
          snapshot_has_drift: boolean;
          source_category: string | null;
          source_shop_name: string | null;
          source_url: string;
          status: Database["public"]["Enums"]["product_status"];
          submitted_at: string | null;
          template_id: string | null;
          title_ar: string;
          updated_at: string;
          use_cases: Json;
          variant_price_high: number | null;
          variant_price_low: number | null;
        };
        SetofOptions: {
          from: "*";
          to: "products";
          isOneToOne: true;
          isSetofReturn: false;
        };
      };
      process_analytics_reports: { Args: never; Returns: number };
      process_data_retention: { Args: never; Returns: Json };
      process_fx_refresh: { Args: never; Returns: number };
      process_product_campaign_schedule: { Args: never; Returns: number };
      process_product_watchlists: { Args: never; Returns: number };
      process_provider_grant_alerts: { Args: never; Returns: number };
      process_saved_search_deliveries: { Args: never; Returns: number };
      product_card_locale: {
        Args: {
          p_currency_code?: string;
          p_language_code?: string;
          p_product_id: string;
        };
        Returns: Json;
      };
      product_detail_locale: {
        Args: {
          p_currency_code?: string;
          p_language_code?: string;
          p_slug: string;
        };
        Returns: Json;
      };
      products_by_ids_locale: {
        Args: { p_language_code?: string; p_product_ids: string[] };
        Returns: Json;
      };
      promotion_expiry_calendar: { Args: never; Returns: Json };
      provider_grant_status: {
        Args: never;
        Returns: {
          access_expires_at: string;
          connected_account: string;
          connected_at: string;
          credential_kind: string;
          is_connected: boolean;
          model_name: string;
          provider_kind: string;
          provider_name: string;
          refresh_expires_at: string;
        }[];
      };
      publish_homepage_layout: {
        Args: {
          p_country_code?: string;
          p_label?: string;
          p_owner_id?: string;
        };
        Returns: Json;
      };
      read_provider_grant: { Args: { p_provider_kind: string }; Returns: Json };
      recompute_scores: { Args: never; Returns: Json };
      related_products_locale: {
        Args: {
          p_currency_code?: string;
          p_language_code?: string;
          p_limit?: number;
          p_product_id: string;
        };
        Returns: Json;
      };
      replace_product_variants: {
        Args: { p_actor_id: string; p_product_id: string; p_variants: Json };
        Returns: Json;
      };
      resolve_media_health: {
        Args: { p_actor_id: string; p_media_ids: string[] };
        Returns: Json;
      };
      restore_homepage_layout: { Args: { p_layout_id: string }; Returns: Json };
      review_product: {
        Args: {
          p_decision: string;
          p_product_id: string;
          p_rejection_note?: string;
        };
        Returns: {
          admin_rating_override: number | null;
          admin_rating_reason: string | null;
          ali_change_diff: Json | null;
          ali_product_id: string;
          approved_at: string | null;
          avg_evaluation_rating: number | null;
          category_id: string;
          cons: Json;
          created_at: string;
          curator_rating: number | null;
          description_ar: string;
          discovery_score: number;
          editor_revision: number;
          editorial_reason_ar: string;
          evaluation_count: number | null;
          id: string;
          is_discovery_pinned: boolean;
          orders_30d: number | null;
          owner_id: string;
          positive_feedback_percent: number | null;
          price_amount: number | null;
          price_currency: string | null;
          price_display: Database["public"]["Enums"]["price_display_mode"];
          price_variant_id: string | null;
          pros: Json;
          rejected_at: string | null;
          rejection_note: string | null;
          slug: string;
          snapshot_has_drift: boolean;
          source_category: string | null;
          source_shop_name: string | null;
          source_url: string;
          status: Database["public"]["Enums"]["product_status"];
          submitted_at: string | null;
          template_id: string | null;
          title_ar: string;
          updated_at: string;
          use_cases: Json;
          variant_price_high: number | null;
          variant_price_low: number | null;
        };
        SetofOptions: {
          from: "*";
          to: "products";
          isOneToOne: true;
          isSetofReturn: false;
        };
      };
      run_scheduled_job: { Args: { p_job_name: string }; Returns: Json };
      save_analytics_report_subscription: {
        Args: {
          p_delivery?: string;
          p_frequency: string;
          p_hour: number;
          p_timezone: string;
          p_weekday?: number;
        };
        Returns: Json;
      };
      save_homepage_draft: {
        Args: { p_blocks: Json; p_country_code?: string; p_owner_id?: string };
        Returns: Json;
      };
      save_product_draft: {
        Args: {
          p_expected_revision: number;
          p_patch: Json;
          p_product_id: string;
        };
        Returns: {
          admin_rating_override: number | null;
          admin_rating_reason: string | null;
          ali_change_diff: Json | null;
          ali_product_id: string;
          approved_at: string | null;
          avg_evaluation_rating: number | null;
          category_id: string;
          cons: Json;
          created_at: string;
          curator_rating: number | null;
          description_ar: string;
          discovery_score: number;
          editor_revision: number;
          editorial_reason_ar: string;
          evaluation_count: number | null;
          id: string;
          is_discovery_pinned: boolean;
          orders_30d: number | null;
          owner_id: string;
          positive_feedback_percent: number | null;
          price_amount: number | null;
          price_currency: string | null;
          price_display: Database["public"]["Enums"]["price_display_mode"];
          price_variant_id: string | null;
          pros: Json;
          rejected_at: string | null;
          rejection_note: string | null;
          slug: string;
          snapshot_has_drift: boolean;
          source_category: string | null;
          source_shop_name: string | null;
          source_url: string;
          status: Database["public"]["Enums"]["product_status"];
          submitted_at: string | null;
          template_id: string | null;
          title_ar: string;
          updated_at: string;
          use_cases: Json;
          variant_price_high: number | null;
          variant_price_low: number | null;
        };
        SetofOptions: {
          from: "*";
          to: "products";
          isOneToOne: true;
          isSetofReturn: false;
        };
      };
      saved_products_locale: {
        Args: { p_currency_code?: string; p_language_code?: string };
        Returns: Json;
      };
      search_products_locale: {
        Args: {
          p_before_id?: string;
          p_before_score?: number;
          p_category_id?: string;
          p_language_code?: string;
          p_limit?: number;
          p_query?: string;
        };
        Returns: Json;
      };
      set_campaign_status: {
        Args: {
          p_campaign_id: string;
          p_status: Database["public"]["Enums"]["campaign_status"];
        };
        Returns: {
          approved_by: string | null;
          archived_at: string | null;
          created_at: string;
          default_description: string;
          default_title: string;
          ends_at: string | null;
          id: string;
          owner_id: string;
          published_at: string | null;
          slug: string;
          starts_at: string | null;
          status: Database["public"]["Enums"]["campaign_status"];
          translations: Json;
          updated_at: string;
        };
        SetofOptions: {
          from: "*";
          to: "product_campaigns";
          isOneToOne: true;
          isSetofReturn: false;
        };
      };
      set_product_publication: {
        Args: {
          p_note?: string;
          p_product_id: string;
          p_status: Database["public"]["Enums"]["product_status"];
        };
        Returns: {
          admin_rating_override: number | null;
          admin_rating_reason: string | null;
          ali_change_diff: Json | null;
          ali_product_id: string;
          approved_at: string | null;
          avg_evaluation_rating: number | null;
          category_id: string;
          cons: Json;
          created_at: string;
          curator_rating: number | null;
          description_ar: string;
          discovery_score: number;
          editor_revision: number;
          editorial_reason_ar: string;
          evaluation_count: number | null;
          id: string;
          is_discovery_pinned: boolean;
          orders_30d: number | null;
          owner_id: string;
          positive_feedback_percent: number | null;
          price_amount: number | null;
          price_currency: string | null;
          price_display: Database["public"]["Enums"]["price_display_mode"];
          price_variant_id: string | null;
          pros: Json;
          rejected_at: string | null;
          rejection_note: string | null;
          slug: string;
          snapshot_has_drift: boolean;
          source_category: string | null;
          source_shop_name: string | null;
          source_url: string;
          status: Database["public"]["Enums"]["product_status"];
          submitted_at: string | null;
          template_id: string | null;
          title_ar: string;
          updated_at: string;
          use_cases: Json;
          variant_price_high: number | null;
          variant_price_low: number | null;
        };
        SetofOptions: {
          from: "*";
          to: "products";
          isOneToOne: true;
          isSetofReturn: false;
        };
      };
      set_product_saved: {
        Args: { p_product_id: string; p_saved: boolean };
        Returns: boolean;
      };
      shop_analytics: {
        Args: { p_days?: number; p_limit?: number };
        Returns: Json;
      };
      submit_product: {
        Args: { p_expected_revision: number; p_product_id: string };
        Returns: {
          admin_rating_override: number | null;
          admin_rating_reason: string | null;
          ali_change_diff: Json | null;
          ali_product_id: string;
          approved_at: string | null;
          avg_evaluation_rating: number | null;
          category_id: string;
          cons: Json;
          created_at: string;
          curator_rating: number | null;
          description_ar: string;
          discovery_score: number;
          editor_revision: number;
          editorial_reason_ar: string;
          evaluation_count: number | null;
          id: string;
          is_discovery_pinned: boolean;
          orders_30d: number | null;
          owner_id: string;
          positive_feedback_percent: number | null;
          price_amount: number | null;
          price_currency: string | null;
          price_display: Database["public"]["Enums"]["price_display_mode"];
          price_variant_id: string | null;
          pros: Json;
          rejected_at: string | null;
          rejection_note: string | null;
          slug: string;
          snapshot_has_drift: boolean;
          source_category: string | null;
          source_shop_name: string | null;
          source_url: string;
          status: Database["public"]["Enums"]["product_status"];
          submitted_at: string | null;
          template_id: string | null;
          title_ar: string;
          updated_at: string;
          use_cases: Json;
          variant_price_high: number | null;
          variant_price_low: number | null;
        };
        SetofOptions: {
          from: "*";
          to: "products";
          isOneToOne: true;
          isSetofReturn: false;
        };
      };
      system_health: { Args: never; Returns: Json };
      trending_products_locale: {
        Args: {
          p_currency_code?: string;
          p_language_code?: string;
          p_limit?: number;
          p_offset?: number;
        };
        Returns: Json;
      };
      write_provider_grant: {
        Args: {
          // Nullable, against the generator. `write_provider_grant` takes a
          // grant whose expiry the provider did not state — AliExpress omits
          // both fields for a non-expiring token — and the columns behind
          // these are nullable. The generator renders a nullable argument
          // without `| null`, which types away a case `connectGrant` really
          // passes. Restore these three after every regeneration.
          p_access_expires_at: string | null;
          p_connected_account?: string | null;
          p_provider_kind: string;
          p_refresh_expires_at: string | null;
          p_tokens: Json;
        };
        Returns: undefined;
      };
      write_provider_key: {
        Args: {
          p_api_key?: string;
          p_model_name?: string;
          p_provider_kind: string;
          p_provider_name?: string;
        };
        Returns: undefined;
      };
    };
    Enums: {
      app_role: "shopper" | "curator" | "administrator";
      campaign_status: "draft" | "scheduled" | "published" | "archived";
      delivery_mode: "in_app" | "device" | "both";
      price_display_mode: "range" | "average" | "variant";
      product_event_type:
        | "view"
        | "save"
        | "unsave"
        | "outbound_buy_tap"
        | "share";
      product_status:
        | "draft"
        | "pending"
        | "approved"
        | "rejected"
        | "unpublished";
      queue_status: "queued" | "running" | "succeeded" | "failed";
      template_field_type:
        | "text"
        | "number"
        | "boolean"
        | "single_select"
        | "multi_select";
    };
    CompositeTypes: {
      [_ in never]: never;
    };
  };
};

type DatabaseWithoutInternals = Omit<Database, "__InternalSupabase">;

type DefaultSchema =
  DatabaseWithoutInternals[Extract<keyof Database, "public">];

export type Tables<
  DefaultSchemaTableNameOrOptions extends
    | keyof (DefaultSchema["Tables"] & DefaultSchema["Views"])
    | { schema: keyof DatabaseWithoutInternals },
  TableName extends DefaultSchemaTableNameOrOptions extends {
    schema: keyof DatabaseWithoutInternals;
  } ? keyof (
      & DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]][
        "Tables"
      ]
      & DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]][
        "Views"
      ]
    )
    : never = never,
> = DefaultSchemaTableNameOrOptions extends {
  schema: keyof DatabaseWithoutInternals;
} ? (
    & DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]][
      "Tables"
    ]
    & DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]][
      "Views"
    ]
  )[TableName] extends {
    Row: infer R;
  } ? R
  : never
  : DefaultSchemaTableNameOrOptions extends keyof (
    & DefaultSchema["Tables"]
    & DefaultSchema["Views"]
  ) ? (
      & DefaultSchema["Tables"]
      & DefaultSchema["Views"]
    )[DefaultSchemaTableNameOrOptions] extends {
      Row: infer R;
    } ? R
    : never
  : never;

export type TablesInsert<
  DefaultSchemaTableNameOrOptions extends
    | keyof DefaultSchema["Tables"]
    | { schema: keyof DatabaseWithoutInternals },
  TableName extends DefaultSchemaTableNameOrOptions extends {
    schema: keyof DatabaseWithoutInternals;
  } ? keyof DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]][
      "Tables"
    ]
    : never = never,
> = DefaultSchemaTableNameOrOptions extends {
  schema: keyof DatabaseWithoutInternals;
} ? DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]][
    "Tables"
  ][TableName] extends {
    Insert: infer I;
  } ? I
  : never
  : DefaultSchemaTableNameOrOptions extends keyof DefaultSchema["Tables"]
    ? DefaultSchema["Tables"][DefaultSchemaTableNameOrOptions] extends {
      Insert: infer I;
    } ? I
    : never
  : never;

export type TablesUpdate<
  DefaultSchemaTableNameOrOptions extends
    | keyof DefaultSchema["Tables"]
    | { schema: keyof DatabaseWithoutInternals },
  TableName extends DefaultSchemaTableNameOrOptions extends {
    schema: keyof DatabaseWithoutInternals;
  } ? keyof DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]][
      "Tables"
    ]
    : never = never,
> = DefaultSchemaTableNameOrOptions extends {
  schema: keyof DatabaseWithoutInternals;
} ? DatabaseWithoutInternals[DefaultSchemaTableNameOrOptions["schema"]][
    "Tables"
  ][TableName] extends {
    Update: infer U;
  } ? U
  : never
  : DefaultSchemaTableNameOrOptions extends keyof DefaultSchema["Tables"]
    ? DefaultSchema["Tables"][DefaultSchemaTableNameOrOptions] extends {
      Update: infer U;
    } ? U
    : never
  : never;

export type Enums<
  DefaultSchemaEnumNameOrOptions extends
    | keyof DefaultSchema["Enums"]
    | { schema: keyof DatabaseWithoutInternals },
  EnumName extends DefaultSchemaEnumNameOrOptions extends {
    schema: keyof DatabaseWithoutInternals;
  } ? keyof DatabaseWithoutInternals[DefaultSchemaEnumNameOrOptions["schema"]][
      "Enums"
    ]
    : never = never,
> = DefaultSchemaEnumNameOrOptions extends {
  schema: keyof DatabaseWithoutInternals;
} ? DatabaseWithoutInternals[DefaultSchemaEnumNameOrOptions["schema"]]["Enums"][
    EnumName
  ]
  : DefaultSchemaEnumNameOrOptions extends keyof DefaultSchema["Enums"]
    ? DefaultSchema["Enums"][DefaultSchemaEnumNameOrOptions]
  : never;

export type CompositeTypes<
  PublicCompositeTypeNameOrOptions extends
    | keyof DefaultSchema["CompositeTypes"]
    | { schema: keyof DatabaseWithoutInternals },
  CompositeTypeName extends PublicCompositeTypeNameOrOptions extends {
    schema: keyof DatabaseWithoutInternals;
  } ? keyof DatabaseWithoutInternals[
      PublicCompositeTypeNameOrOptions["schema"]
    ]["CompositeTypes"]
    : never = never,
> = PublicCompositeTypeNameOrOptions extends {
  schema: keyof DatabaseWithoutInternals;
} ? DatabaseWithoutInternals[PublicCompositeTypeNameOrOptions["schema"]][
    "CompositeTypes"
  ][CompositeTypeName]
  : PublicCompositeTypeNameOrOptions extends
    keyof DefaultSchema["CompositeTypes"]
    ? DefaultSchema["CompositeTypes"][PublicCompositeTypeNameOrOptions]
  : never;

export const Constants = {
  public: {
    Enums: {
      app_role: ["shopper", "curator", "administrator"],
      campaign_status: ["draft", "scheduled", "published", "archived"],
      delivery_mode: ["in_app", "device", "both"],
      price_display_mode: ["range", "average", "variant"],
      product_event_type: [
        "view",
        "save",
        "unsave",
        "outbound_buy_tap",
        "share",
      ],
      product_status: [
        "draft",
        "pending",
        "approved",
        "rejected",
        "unpublished",
      ],
      queue_status: ["queued", "running", "succeeded", "failed"],
      template_field_type: [
        "text",
        "number",
        "boolean",
        "single_select",
        "multi_select",
      ],
    },
  },
} as const;
